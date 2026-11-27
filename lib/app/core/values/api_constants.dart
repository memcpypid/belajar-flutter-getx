import 'dart:io';
import 'package:flutter/foundation.dart';

/// Konfigurasi URL dan Endpoint API Backend
class ApiConstants {
  ApiConstants._();
  static const String customBaseUrl =
      'http://192.168.13.100:3000'; //domain https://api.example.com

  static String get baseUrl {
    if (customBaseUrl.isNotEmpty) {
      return customBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static const String apiPrefix = '/api/v1';

  // Auth endpoints
  static const String login = '$apiPrefix/auth/login';
  static const String register = '$apiPrefix/auth/register';
  static const String refresh = '$apiPrefix/auth/refresh';
  static const String logout = '$apiPrefix/auth/logout';
  static const String me = '$apiPrefix/users/me';

  // Todo endpoints
  static const String todos = '$apiPrefix/todos';
  static String todoDetail(String id) => '$apiPrefix/todos/$id';
  static String todoToggle(String id) => '$apiPrefix/todos/$id/toggle';
}
