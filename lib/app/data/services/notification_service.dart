import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Service untuk mengelola Local Notifications menggunakan flutter_local_notifications v23.
///
/// Notifikasi digunakan untuk:
/// - Konfirmasi saat Todo berhasil ditambahkan
/// - Notifikasi saat Todo selesai (completed)
/// - Welcome summary saat app dibuka (jika ada todo aktif)
/// - Reminder harian setiap hari jam 09:00 WIB
class NotificationService extends GetxService {
  static NotificationService get to => Get.find();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ─── NOTIFICATION IDs ───
  static const int _idTodoAdded = 1001;
  static const int _idTodoCompleted = 1002;
  static const int _idWelcome = 1003;
  static const int _idDailyReminder = 2001;

  // ─── CHANNEL IDs (Android) ───
  static const String _channelTodo = 'todo_channel';
  static const String _channelReminder = 'reminder_channel';
  static const String channelPush = 'push_notification_channel';

  final RxBool isPermissionGranted = false.obs;

  /// Inisialisasi service, harus dipanggil di main() sebelum runApp
  Future<NotificationService> init() async {
    // Inisialisasi timezone
    tz.initializeTimeZones();
    _setLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // v23 initialize menggunakan named parameter `settings`
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _createPushNotificationChannel();
    await _requestPermissions();

    return this;
  }

  /// Buat notification channel high-importance untuk FCM Push Notification (Android 8+)
  Future<void> _createPushNotificationChannel() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    const channel = AndroidNotificationChannel(
      channelPush,
      'Push Notifications (FCM)',
      description: 'Notifikasi push dari Firebase Cloud Messaging',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );
    await androidPlugin?.createNotificationChannel(channel);
  }

  /// Set timezone lokal Indonesia (WIB)
  void _setLocalTimezone() {
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      // Fallback jika timezone tidak ditemukan
    }
  }

  /// Request permission notifikasi dari user
  Future<void> _requestPermissions() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted =
            await androidPlugin?.requestNotificationsPermission() ?? false;
        isPermissionGranted.value = granted;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted =
            await iosPlugin?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
        isPermissionGranted.value = granted;
      } else {
        isPermissionGranted.value = true;
      }
    } catch (e) {
      debugPrint('[NotificationService] Permission error: $e');
      isPermissionGranted.value = false;
    }
  }

  /// Callback saat notifikasi di-tap oleh user
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint(
      '[NotificationService] Notification tapped: ${response.payload}',
    );
    // Bisa diarahkan ke halaman tertentu berdasarkan payload
  }

  // ─────────────────── NOTIFICATION DETAILS ───────────────────

  NotificationDetails get _todoDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelTodo,
      'Todo Notifications',
      channelDescription: 'Notifikasi untuk aktivitas Todo',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  NotificationDetails get _reminderDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelReminder,
      'Daily Reminder',
      channelDescription: 'Pengingat harian untuk cek Todo',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      playSound: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: true,
    ),
  );

  NotificationDetails get _pushDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      channelPush,
      'Push Notifications (FCM)',
      channelDescription: 'Notifikasi push dari Firebase Cloud Messaging',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  // ─────────────────── PUBLIC METHODS ───────────────────

  /// Tampilkan Push Notification (FCM) saat aplikasi di foreground
  Future<void> showPushNotification({
    required String title,
    required String body,
    String? payload,
    int? id,
  }) async {
    await _show(
      id: id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      payload: payload,
      details: _pushDetails,
    );
  }

  /// Tampilkan notifikasi saat Todo baru berhasil ditambahkan
  Future<void> showTodoAdded({
    required String todoTitle,
    String priority = 'medium',
  }) async {
    final emoji = _priorityEmoji(priority);
    await _show(
      id: _idTodoAdded,
      title: 'Tugas Ditambahkan!',
      body: '$emoji "$todoTitle" berhasil disimpan.',
      payload: 'todo_added',
      details: _todoDetails,
    );
  }

  /// Tampilkan notifikasi saat Todo selesai di-toggle completed
  Future<void> showTodoCompleted({required String todoTitle}) async {
    await _show(
      id: _idTodoCompleted,
      title: 'Tugas Selesai!',
      body: 'Kerja bagus! "$todoTitle" sudah kamu tandai selesai.',
      payload: 'todo_completed',
      details: _todoDetails,
    );
  }

  /// Tampilkan notifikasi ringkasan saat app pertama dibuka
  Future<void> showWelcomeSummary({
    required int activeTodos,
    required String userName,
  }) async {
    if (activeTodos == 0) return;
    await _show(
      id: _idWelcome,
      title: 'Halo, $userName!',
      body: 'Kamu punya $activeTodos tugas yang belum selesai. Yuk kerjain!',
      payload: 'welcome_summary',
      details: _todoDetails,
    );
  }

  /// Jadwalkan reminder harian setiap hari jam 09:00 WIB
  Future<void> scheduleDailyReminder({required int activeTodosCount}) async {
    await cancelDailyReminder();
    if (activeTodosCount == 0) return;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);

    // Jika jam 09:00 sudah lewat hari ini, jadwalkan besok
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    try {
      // v23 zonedSchedule menggunakan named parameters
      await _plugin.zonedSchedule(
        id: _idDailyReminder,
        title: 'Reminder Todo Harian',
        body: 'Ada $activeTodosCount tugas menunggumu hari ini. Semangat! 💪',
        scheduledDate: scheduled,
        notificationDetails: _reminderDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_reminder',
      );
      debugPrint(
        '[NotificationService] Daily reminder dijadwalkan: $scheduled',
      );
    } catch (e) {
      debugPrint('[NotificationService] Gagal jadwalkan reminder: $e');
    }
  }

  /// Batalkan daily reminder
  Future<void> cancelDailyReminder() async {
    // v23 cancel menggunakan named parameter `id`
    await _plugin.cancel(id: _idDailyReminder);
  }

  /// Batalkan semua notifikasi
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ─────────────────── PRIVATE HELPERS ───────────────────

  Future<void> _show({
    required int id,
    required String title,
    required String body,
    required NotificationDetails details,
    String? payload,
  }) async {
    try {
      // v23 show menggunakan named parameters
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (e) {
      debugPrint('[NotificationService] Error showing notification: $e');
    }
  }

  String _priorityEmoji(String priority) {
    switch (priority) {
      case 'high':
        return '';
      case 'medium':
        return '';
      case 'low':
        return '';
      default:
        return '';
    }
  }
}
