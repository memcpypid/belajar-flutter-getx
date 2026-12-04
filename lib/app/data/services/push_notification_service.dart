import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../firebase_options.dart';
import '../../modules/home/controllers/home_controller.dart';
import '../../routes/app_pages.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint(
    '[FCM Background] MessageId: ${message.messageId}, '
    'Title: ${message.notification?.title}, '
    'Data: ${message.data}',
  );
}

class PushNotificationService extends GetxService {
  static PushNotificationService get to => Get.find();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  final RxString fcmToken = ''.obs;

  final Rx<AuthorizationStatus> permissionStatus =
      AuthorizationStatus.notDetermined.obs;

  final Rxn<RemoteMessage> lastMessage = Rxn<RemoteMessage>();

  final RxBool isSubscribedToTopic = false.obs;

  static const String defaultTopic = 'todo_updates';

  Future<PushNotificationService> init() async {
    await _requestPermission();

    await _configureForegroundOptions();

    _setupMessageListeners();

    await _loadToken();

    _listenTokenRefresh();

    await subscribeToTopic(defaultTopic);

    return this;
  }

  // Request permission
  Future<void> _requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      permissionStatus.value = settings.authorizationStatus;

      debugPrint('[FCM] Permission: ${settings.authorizationStatus.name}');
    } catch (e) {
      debugPrint('[FCM] Permission error: $e');
    }
  }

  // Foreground presentation
  Future<void> _configureForegroundOptions() async {
    try {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      debugPrint('[FCM] Foreground options error: $e');
    }
  }

  // Get standard FCM registration token
  Future<String?> _loadToken() async {
    try {
      final token = await _messaging.getToken();

      if (token != null && token.isNotEmpty) {
        fcmToken.value = token;

        debugPrint('[FCM] Registration Token: $token');
      } else {
        debugPrint('[FCM] Token belum tersedia');
      }

      return token;
    } catch (e) {
      debugPrint('[FCM] Get token error: $e');
      return null;
    }
  }

  Future<String?> refreshToken() {
    return _loadToken();
  }

  // Listen token refresh
  void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen(
      (newToken) {
        fcmToken.value = newToken;

        debugPrint('[FCM] Token refreshed: $newToken');

        // TODO: Kirim token terbaru ke backend
      },
      onError: (error) {
        debugPrint('[FCM] Token refresh error: $error');
      },
    );
  }

  // Message listeners
  void _setupMessageListeners() {
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpened);

    _checkInitialMessage();
  }

  Future<void> _checkInitialMessage() async {
    try {
      final message = await _messaging.getInitialMessage();

      if (message != null) {
        debugPrint('[FCM] Opened from terminated: ${message.messageId}');

        _handleNotificationOpened(message);
      }
    } catch (e) {
      debugPrint('[FCM] Initial message error: $e');
    }
  }

  // Foreground message
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    lastMessage.value = message;

    final notification = message.notification;

    final title =
        notification?.title ??
        message.data['title']?.toString() ??
        'Pesan Baru';

    final body =
        notification?.body ??
        message.data['body']?.toString() ??
        'Ada pembaruan untukmu.';

    debugPrint('[FCM Foreground] $title: $body');

    if (Get.isRegistered<NotificationService>()) {
      await NotificationService.to.showPushNotification(
        title: title,
        body: body,
        payload: jsonEncode(message.data),
      );
    }

    if (message.data['action'] == 'refresh_todos' &&
        Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().fetchTodos();
    }
  }

  // Notification opened
  void _handleNotificationOpened(RemoteMessage message) {
    lastMessage.value = message;

    debugPrint('[FCM Opened] data=${message.data}');

    final route = message.data['route']?.toString();

    if (route != null && route.isNotEmpty) {
      Get.toNamed(route);
    } else if (Get.currentRoute != Routes.HOME &&
        Get.isRegistered<HomeController>()) {
      Get.toNamed(Routes.HOME);
    }
  }

  // Subscribe topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);

      if (topic == defaultTopic) {
        isSubscribedToTopic.value = true;
      }

      debugPrint('[FCM] Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('[FCM] Subscribe error: $e');
    }
  }

  // Unsubscribe topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);

      if (topic == defaultTopic) {
        isSubscribedToTopic.value = false;
      }

      debugPrint('[FCM] Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('[FCM] Unsubscribe error: $e');
    }
  }
}
