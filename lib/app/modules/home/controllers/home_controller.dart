import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/todo_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/todo_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../data/services/storage_service.dart';

class HomeController extends GetxController {
  final TodoRepository todoRepository;

  HomeController({required this.todoRepository});

  // ─── SERVICES LOCAL CACHE (GETSTORAGE & SHARED PREFERENCES) ───
  final GetStorageService _getStorageService = GetStorageService();
  final SharedPrefService _sharedPrefService = SharedPrefService();

  final Rx<StorageProviderType> activeStorageType =
      StorageProviderType.getStorage.obs;

  BaseStorageService get currentStorage =>
      activeStorageType.value == StorageProviderType.getStorage
          ? _getStorageService
          : _sharedPrefService;

  // ─── STATE TODOS & FILTER ───
  final RxList<TodoModel> todos = <TodoModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString filterStatus = 'all'.obs; // 'all', 'active', 'completed'
  final RxString filterPriority = 'all'.obs; // 'all', 'low', 'medium', 'high'

  // ─── THEME & USER ───
  final RxBool isDarkMode = true.obs;
  UserModel? get currentUser => AuthService.to.currentUser.value;

  // ─── STATS ───
  int get totalTodos => todos.length;
  int get completedTodos => todos.where((t) => t.isCompleted).length;
  int get activeTodos => todos.where((t) => !t.isCompleted).length;

  List<TodoModel> get filteredTodos {
    List<TodoModel> result = todos.toList();

    // Filter by status
    if (filterStatus.value == 'active') {
      result = result.where((t) => !t.isCompleted).toList();
    } else if (filterStatus.value == 'completed') {
      result = result.where((t) => t.isCompleted).toList();
    }

    // Filter by priority
    if (filterPriority.value != 'all') {
      result = result.where((t) => t.priority == filterPriority.value).toList();
    }

    return result;
  }

  @override
  void onInit() {
    super.onInit();
    _initThemeAndStorage();
    fetchTodos();
  }

  // ─── NOTIFICATION HELPER ───
  NotificationService? get _notif =>
      Get.isRegistered<NotificationService>() ? NotificationService.to : null;

  /// Kirim welcome notification setelah todos berhasil dimuat
  void _sendWelcomeNotification() {
    final user = currentUser;
    if (user != null && activeTodos > 0) {
      _notif?.showWelcomeSummary(
        activeTodos: activeTodos,
        userName: user.name,
      );
    }
  }

  /// Jadwalkan daily reminder berdasarkan jumlah todo aktif saat ini
  void _updateDailyReminder() {
    _notif?.scheduleDailyReminder(activeTodosCount: activeTodos);
  }

  /// Inisialisasi storage service & load theme
  Future<void> _initThemeAndStorage() async {
    await _getStorageService.init();
    await _sharedPrefService.init();

    final savedTheme = await currentStorage.loadTheme();
    if (savedTheme != null) {
      isDarkMode.value = savedTheme;
      AppColors.setTheme(dark: isDarkMode.value);
      Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    }
  }

  /// Memuat daftar todos dari Backend API (dengan fallback cache lokal)
  Future<void> fetchTodos() async {
    isLoading.value = true;
    try {
      final remoteTodos = await todoRepository.getTodos();
      todos.assignAll(remoteTodos);

      // Simpan ke local cache untuk offline persistence
      await currentStorage.saveTodos(todos.toList());

      // Kirim welcome notification & update daily reminder
      _sendWelcomeNotification();
      _updateDailyReminder();
    } catch (e) {
      // Jika koneksi server bermasalah, gunakan data tersimpan di local cache
      final cached = await currentStorage.loadTodos();
      if (cached.isNotEmpty) {
        todos.assignAll(cached);
      }

      final message = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Sinkronisasi API',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.cardBg,
        colorText: AppColors.textPrimary,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> addTodo({
    required String title,
    String description = '',
    String priority = 'medium',
  }) async {
    if (title.trim().isEmpty) return;

    try {
      final newTodo = await todoRepository.createTodo(
        title: title.trim(),
        description: description.trim(),
        priority: priority,
      );

      todos.insert(0, newTodo);
      await currentStorage.saveTodos(todos.toList());

      // 🔔 Notifikasi: todo berhasil ditambahkan
      await _notif?.showTodoAdded(
        todoTitle: newTodo.title,
        priority: newTodo.priority,
      );

      // Update daily reminder dengan jumlah todo terbaru
      _updateDailyReminder();

      Get.snackbar(
        'Berhasil Ditambahkan',
        'Tugas "${newTodo.title}" berhasil disimpan di server',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.cardBg,
        colorText: AppColors.textPrimary,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Gagal Menyimpan',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.high.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }


  Future<void> toggleTodo(String id) async {
    final index = todos.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final original = todos[index];
    // Optimistic UI update
    todos[index] = original.copyWith(isCompleted: !original.isCompleted);
    todos.refresh();

    try {
      final updated = await todoRepository.toggleTodo(id);
      todos[index] = updated;
      todos.refresh();
      await currentStorage.saveTodos(todos.toList());

      // 🔔 Notifikasi: hanya saat di-mark SELESAI (bukan di-uncheck)
      if (updated.isCompleted) {
        await _notif?.showTodoCompleted(todoTitle: updated.title);
        _updateDailyReminder(); // Update reminder karena jumlah todo aktif berkurang
      }
    } catch (e) {
      // Revert if API failed
      todos[index] = original;
      todos.refresh();

      final message = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Gagal Memperbarui',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.high.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Update data Todo via Backend API
  Future<void> updateTodo({
    required String id,
    required String title,
    String description = '',
    String priority = 'medium',
  }) async {
    if (title.trim().isEmpty) return;
    final index = todos.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final current = todos[index];

    try {
      final updated = await todoRepository.updateTodo(
        id: id,
        title: title.trim(),
        description: description.trim(),
        priority: priority,
        isCompleted: current.isCompleted,
      );

      todos[index] = updated;
      todos.refresh();
      await currentStorage.saveTodos(todos.toList());

      Get.snackbar(
        'Tugas Diperbarui',
        'Perubahan berhasil disimpan ke server',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.cardBg,
        colorText: AppColors.textPrimary,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Gagal Memperbarui',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.high.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Hapus Todo via Backend API
  Future<void> deleteTodo(String id) async {
    final index = todos.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final removed = todos[index];
    todos.removeAt(index);

    try {
      await todoRepository.deleteTodo(id);
      await currentStorage.saveTodos(todos.toList());

      Get.snackbar(
        'Tugas Dihapus',
        '"${removed.title}" telah dihapus dari server',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.cardBg,
        colorText: AppColors.textPrimary,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      // Revert if API failed
      todos.insert(index, removed);

      final message = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Gagal Menghapus',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.high.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Logout akun
  Future<void> logout() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Logout', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.high,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (Get.isRegistered<AuthRepository>()) {
      await Get.find<AuthRepository>().logout(AuthService.to.refreshToken.value);
    }
    await AuthService.to.clearSession();
  }

  /// Switch Storage Provider (GetStorage <-> SharedPreferences)
  Future<void> switchStorageProvider(StorageProviderType type) async {
    if (activeStorageType.value == type) return;
    activeStorageType.value = type;

    // Simpan data terkini ke storage baru
    await currentStorage.saveTodos(todos.toList());

    Get.snackbar(
      'Storage Berganti!',
      'Sekarang aktif: ${currentStorage.name}',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    AppColors.setTheme(dark: isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);

    await _getStorageService.saveTheme(isDarkMode.value);
    await _sharedPrefService.saveTheme(isDarkMode.value);
  }

  void setFilter(String status) {
    filterStatus.value = status;
  }

  void setPriorityFilter(String priority) {
    filterPriority.value = priority;
  }
}
