import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/data/providers/api_provider.dart';
import 'app/data/repositories/auth_repository.dart';
import 'app/data/repositories/todo_repository.dart';
import 'app/data/services/auth_service.dart';
import 'app/data/services/notification_service.dart';
import 'app/data/services/push_notification_service.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase menggunakan konfigurasi hasil FlutterFire CLI
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Daftarkan background message handler FCM sebelum runApp
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Inisialisasi local storage GetStorage
  await GetStorage.init();

  // Inisialisasi Global Services & Providers
  final authService = await Get.putAsync(() => AuthService().init());
  await Get.putAsync(() => NotificationService().init());
  await Get.putAsync(() => PushNotificationService().init());
  Get.put(ApiProvider(), permanent: true);
  Get.lazyPut(() => AuthRepository(apiProvider: Get.find()), fenix: true);
  Get.lazyPut(() => TodoRepository(apiProvider: Get.find()), fenix: true);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    GetMaterialApp(
      title: "Todo List - GetX",
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      initialRoute: authService.isLoggedIn ? Routes.HOME : Routes.LOGIN,
      getPages: AppPages.routes,
    ),
  );
}

ThemeData _darkTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: const Color(0xFF0F0F1A),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF6C63FF),
      secondary: Color(0xFF48C6EF),
      surface: Color(0xFF1A1A2E),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF1A1A2E),
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

ThemeData _lightTheme() {
  return ThemeData.light().copyWith(
    scaffoldBackgroundColor: const Color(0xFFF2F2FF),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF6C63FF),
      secondary: Color(0xFF48C6EF),
      surface: Color(0xFFFFFFFF),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
      contentTextStyle: const TextStyle(color: Color(0xFF1A1A2E)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
