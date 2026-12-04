import 'package:belajar_flutter_get/app/core/theme/app_colors.dart';
import 'package:belajar_flutter_get/app/data/models/todo_model.dart';
import 'package:belajar_flutter_get/app/data/services/notification_service.dart';
import 'package:belajar_flutter_get/app/data/services/push_notification_service.dart';
import 'package:belajar_flutter_get/app/data/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      AppColors.isDark;
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildStatsRow(),
              _buildFilterBar(),
              Expanded(child: _buildTodoList()),
            ],
          ),
        ),
        floatingActionButton: _buildFab(),
      );
    });
  }

  // ─────────────────── HEADER ───────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.currentUser != null
                          ? 'Halo, ${controller.currentUser!.name}! 👋'
                          : 'My Tasks',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Obx(
                      () => Text(
                        '${controller.activeTodos} tugas tersisa',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Theme toggle button
              Obx(
                () => GestureDetector(
                  onTap: controller.toggleTheme,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => RotationTransition(
                          turns: animation,
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: controller.isDarkMode.value
                            ? const Icon(
                                Icons.light_mode_rounded,
                                key: ValueKey('light'),
                                color: Color(0xFFFFBE0B),
                                size: 20,
                              )
                            : const Icon(
                                Icons.dark_mode_rounded,
                                key: ValueKey('dark'),
                                color: Color(0xFF6C63FF),
                                size: 20,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Logout Button
              GestureDetector(
                onTap: controller.logout,
                child: Tooltip(
                  message: 'Keluar dari akun',
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.logout_rounded,
                        color: AppColors.high,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // 🔔 Test Notification Button
              GestureDetector(
                onTap: () => _showNotificationTestSheet(),
                child: Tooltip(
                  message: 'Test Notifikasi',
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.notifications_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Storage Provider Switcher Button (GetStorage & SharedPreferences)
          Obx(
            () {
              final isGetStorage =
                  controller.activeStorageType.value == StorageProviderType.getStorage;
              return GestureDetector(
                onTap: () {
                  controller.switchStorageProvider(
                    isGetStorage
                        ? StorageProviderType.sharedPreferences
                        : StorageProviderType.getStorage,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isGetStorage ? const Color(0xFF48C6EF) : const Color(0xFFFF9F43),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Cache: ${controller.currentStorage.name}',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ─────────────────── NOTIFICATION TEST SHEET ───────────────────
  void _showNotificationTestSheet() {
    final notif = Get.isRegistered<NotificationService>()
        ? NotificationService.to
        : null;
    final pushNotif = Get.isRegistered<PushNotificationService>()
        ? PushNotificationService.to
        : null;

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '🔔 Notifikasi & Push (FCM)',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Coba local notification & salin FCM Token untuk uji push dari Firebase Console.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              if (pushNotif != null) ...[
                const SizedBox(height: 16),
                Obx(() {
                  final token = pushNotif.fcmToken.value;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.cloud_done_rounded,
                              color: Color(0xFFFF9F43),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Firebase Cloud Messaging Token',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                await pushNotif.refreshToken();
                              },
                              child: Icon(
                                Icons.refresh_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          token.isEmpty
                              ? 'Token belum tersedia (pastikan Google Play Services aktif)'
                              : token,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                        if (token.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: token),
                                    );
                                    Get.snackbar(
                                      'FCM Token Disalin!',
                                      'Paste di Firebase Console -> Messaging -> Send test message',
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: AppColors.cardBg,
                                      colorText: AppColors.textPrimary,
                                    );
                                  },
                                  icon: const Icon(Icons.copy_rounded, size: 15),
                                  label: const Text(
                                    'Salin Token',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: BorderSide(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () {
                                  if (pushNotif.isSubscribedToTopic.value) {
                                    pushNotif.unsubscribeFromTopic(
                                      PushNotificationService.defaultTopic,
                                    );
                                  } else {
                                    pushNotif.subscribeToTopic(
                                      PushNotificationService.defaultTopic,
                                    );
                                  }
                                },
                                icon: Icon(
                                  pushNotif.isSubscribedToTopic.value
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_none_rounded,
                                  size: 15,
                                ),
                                label: Text(
                                  pushNotif.isSubscribedToTopic.value
                                      ? 'Topic: ON'
                                      : 'Topic: OFF',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor:
                                      pushNotif.isSubscribedToTopic.value
                                          ? const Color(0xFF2ED573)
                                          : AppColors.textSecondary,
                                  side: BorderSide(color: AppColors.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
              const SizedBox(height: 16),
              _buildNotifTestTile(
                icon: Icons.bolt_rounded,
                color: const Color(0xFFFF9F43),
                title: 'Simulasi: Foreground Push (FCM)',
                subtitle: 'Tampilkan contoh push notification di foreground',
                onTap: () {
                  Get.back();
                  notif?.showPushNotification(
                    title: 'Push Notification Masuk!',
                    body: 'Ini simulasi pesan FCM saat aplikasi foreground.',
                    payload: '{"action":"refresh_todos"}',
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildNotifTestTile(
                icon: Icons.add_task_rounded,
                color: AppColors.primary,
                title: 'Simulasi: Tambah Todo',
                subtitle: 'Notifikasi muncul saat todo berhasil ditambahkan',
                onTap: () {
                  Get.back();
                  notif?.showTodoAdded(
                    todoTitle: 'Beli kopi & roti bakar',
                    priority: 'high',
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildNotifTestTile(
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF2ED573),
                title: 'Simulasi: Todo Selesai',
                subtitle: 'Notifikasi muncul saat todo di-mark completed',
                onTap: () {
                  Get.back();
                  notif?.showTodoCompleted(todoTitle: 'Meeting dengan klien');
                },
              ),
              const SizedBox(height: 10),
              _buildNotifTestTile(
                icon: Icons.waving_hand_rounded,
                color: const Color(0xFFFFBE0B),
                title: 'Simulasi: Welcome Summary',
                subtitle: 'Ringkasan todo aktif saat app dibuka',
                onTap: () {
                  Get.back();
                  notif?.showWelcomeSummary(
                    activeTodos: controller.activeTodos,
                    userName: controller.currentUser?.name ?? 'Bos',
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildNotifTestTile(
                icon: Icons.alarm_rounded,
                color: const Color(0xFF48C6EF),
                title: 'Jadwalkan Daily Reminder',
                subtitle: 'Pengingat otomatis setiap hari jam 09:00 WIB',
                onTap: () {
                  Get.back();
                  notif?.scheduleDailyReminder(
                    activeTodosCount: controller.activeTodos,
                  );
                  Get.snackbar(
                    '⏰ Reminder Dijadwalkan!',
                    'Kamu akan diingatkan setiap hari jam 09:00 WIB.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.cardBg,
                    colorText: AppColors.textPrimary,
                    duration: const Duration(seconds: 3),
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildNotifTestTile(
                icon: Icons.notifications_off_rounded,
                color: AppColors.high,
                title: 'Batalkan Semua Notifikasi',
                subtitle: 'Hapus semua notifikasi & reminder yang terjadwal',
                onTap: () {
                  Get.back();
                  notif?.cancelAll();
                  Get.snackbar(
                    'Notifikasi Dibatalkan',
                    'Semua jadwal notifikasi telah dihapus.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.cardBg,
                    colorText: AppColors.textPrimary,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildNotifTestTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Icon(icon, color: color, size: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  // ─────────────────── STATS ───────────────────
  Widget _buildStatsRow() {
    return Obx(() {
      final total = controller.totalTodos;
      final completed = controller.completedTodos;
      final progress = total == 0 ? 0.0 : completed / total;

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF48C6EF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatChip('Total', total.toString()),
                const SizedBox(width: 12),
                _buildStatChip('Selesai', completed.toString()),
                const SizedBox(width: 12),
                _buildStatChip('Aktif', controller.activeTodos.toString()),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '${(progress * 100).toInt()}% Selesai',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 8,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────── FILTER BAR ───────────────────
  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() {
              AppColors.isDark; // track AppColors._isDark for theme changes
              return Row(
                children: [
                  _buildFilterChip(
                    'Semua',
                    'all',
                    controller.filterStatus.value,
                    controller.setFilter,
                  ),
                  _buildFilterChip(
                    'Aktif',
                    'active',
                    controller.filterStatus.value,
                    controller.setFilter,
                  ),
                  _buildFilterChip(
                    'Selesai',
                    'completed',
                    controller.filterStatus.value,
                    controller.setFilter,
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() {
              AppColors.isDark; // track AppColors._isDark for theme changes
              return Row(
                children: [
                  _buildPriorityFilterChip(
                    'Semua',
                    'all',
                    controller.filterPriority.value,
                  ),
                  _buildPriorityFilterChip(
                    'Tinggi',
                    'high',
                    controller.filterPriority.value,
                  ),
                  _buildPriorityFilterChip(
                    'Sedang',
                    'medium',
                    controller.filterPriority.value,
                  ),
                  _buildPriorityFilterChip(
                    'Rendah',
                    'low',
                    controller.filterPriority.value,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    String current,
    Function(String) onTap,
  ) {
    final isSelected = current == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityFilterChip(String label, String value, String current) {
    final isSelected = current == value;
    final color = _getPriorityColor(value);
    return GestureDetector(
      onTap: () => controller.setPriorityFilter(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != 'all') ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────── TODO LIST ───────────────────
  Widget _buildTodoList() {
    return Obx(() {
      AppColors.isDark; // track AppColors._isDark for theme changes
      if (controller.isLoading.value && controller.todos.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }
      final items = controller.filteredTodos;
      if (items.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.fetchTodos,
          color: AppColors.primary,
          backgroundColor: AppColors.cardBg,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: 350,
              child: _buildEmptyState(),
            ),
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: controller.fetchTodos,
        color: AppColors.primary,
        backgroundColor: AppColors.cardBg,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
          itemCount: items.length,
          itemBuilder: (context, index) => _buildTodoCard(items[index]),
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt_rounded, size: 80, color: AppColors.border),
          const SizedBox(height: 16),
          Text(
            'Tidak ada tugas',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tekan + untuk menambahkan tugas baru',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoCard(TodoModel todo) {
    final priorityColor = _getPriorityColor(todo.priority);
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade800,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => controller.deleteTodo(todo.id),
      child: GestureDetector(
        onTap: () => _showEditDialog(todo),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: todo.isCompleted
                  ? AppColors.border
                  : priorityColor.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: AppColors.isDark
                ? []
                : [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox
                GestureDetector(
                  onTap: () => controller.toggleTodo(todo.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: todo.isCompleted
                          ? AppColors.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: todo.isCompleted
                            ? AppColors.primary
                            : AppColors.borderSubtle,
                        width: 2,
                      ),
                    ),
                    child: todo.isCompleted
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 14),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: TextStyle(
                          color: todo.isCompleted
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: AppColors.textMuted,
                        ),
                      ),
                      if (todo.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description,
                          style: TextStyle(
                            color: todo.isCompleted
                                ? AppColors.border
                                : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: priorityColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: priorityColor.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              _getPriorityLabel(todo.priority),
                              style: TextStyle(
                                color: priorityColor,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.access_time_rounded,
                            color: AppColors.textMuted,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(todo.createdAt),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showEditDialog(todo),
                  child: Icon(
                    Icons.edit_rounded,
                    color: AppColors.borderSubtle,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────── FAB ───────────────────
  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: _showAddDialog,
      backgroundColor: AppColors.primary,
      elevation: 8,
      icon: const Icon(Icons.add_rounded, color: Colors.white),
      label: const Text(
        'Tambah Tugas',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ─────────────────── DIALOGS ───────────────────
  void _showAddDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final RxString priority = 'medium'.obs;

    Get.bottomSheet(
      _buildFormSheet(
        title: 'Tambah Tugas Baru',
        titleController: titleController,
        descController: descController,
        priority: priority,
        onSubmit: () {
          controller.addTodo(
            title: titleController.text,
            description: descController.text,
            priority: priority.value,
          );
          Get.back();
        },
        submitLabel: 'Tambah',
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showEditDialog(TodoModel todo) {
    final titleController = TextEditingController(text: todo.title);
    final descController = TextEditingController(text: todo.description);
    final RxString priority = todo.priority.obs;

    Get.bottomSheet(
      _buildFormSheet(
        title: 'Edit Tugas',
        titleController: titleController,
        descController: descController,
        priority: priority,
        onSubmit: () {
          controller.updateTodo(
            id: todo.id,
            title: titleController.text,
            description: descController.text,
            priority: priority.value,
          );
          Get.back();
        },
        submitLabel: 'Simpan',
        onDelete: () {
          Get.back();
          controller.deleteTodo(todo.id);
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildFormSheet({
    required String title,
    required TextEditingController titleController,
    required TextEditingController descController,
    required RxString priority,
    required VoidCallback onSubmit,
    required String submitLabel,
    VoidCallback? onDelete,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_rounded,
                        color: Colors.red,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: titleController,
              label: 'Judul Tugas',
              hint: 'Apa yang ingin dikerjakan?',
              icon: Icons.title_rounded,
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: descController,
              label: 'Deskripsi (opsional)',
              hint: 'Tambahkan deskripsi...',
              icon: Icons.notes_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Text(
              'Prioritas',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => Row(
                children: [
                  _buildPriorityOption('high', 'Tinggi', priority),
                  const SizedBox(width: 10),
                  _buildPriorityOption('medium', 'Sedang', priority),
                  const SizedBox(width: 10),
                  _buildPriorityOption('low', 'Rendah', priority),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  submitLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.textMuted),
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            filled: true,
            fillColor: AppColors.inputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: maxLines > 1 ? 14 : 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityOption(String value, String label, RxString current) {
    final isSelected = current.value == value;
    final color = _getPriorityColor(value);
    return Expanded(
      child: GestureDetector(
        onTap: () => current.value = value,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.15)
                : AppColors.inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? color : AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────── HELPERS ───────────────────
  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return AppColors.high;
      case 'medium':
        return AppColors.medium;
      case 'low':
        return AppColors.low;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return 'Tinggi';
      case 'medium':
        return 'Sedang';
      case 'low':
        return 'Rendah';
      default:
        return priority;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Hari ini';
    if (diff.inDays == 1) return 'Kemarin';
    return '${diff.inDays} hari lalu';
  }
}
