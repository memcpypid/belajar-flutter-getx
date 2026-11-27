import 'package:get/get.dart';
import '../../core/values/api_constants.dart';
import '../services/auth_service.dart';

class ApiProvider extends GetConnect {
  @override
  void onInit() {
    httpClient.baseUrl = ApiConstants.baseUrl;
    httpClient.timeout = const Duration(seconds: 15);

    // Request Interceptor: Menambahkan Bearer Token secara otomatis
    httpClient.addRequestModifier<dynamic>((request) {
      if (Get.isRegistered<AuthService>()) {
        final authService = AuthService.to;
        if (authService.isLoggedIn) {
          request.headers['Authorization'] = 'Bearer ${authService.token.value}';
        }
      }
      request.headers['Content-Type'] = 'application/json';
      request.headers['Accept'] = 'application/json';
      return request;
    });

    // Response Interceptor: Tangani 401 Unauthorized
    httpClient.addResponseModifier((request, response) {
      if (response.statusCode == 401) {
        final path = request.url.path;
        final isAuthRoute =
            path.contains('/auth/login') || path.contains('/auth/register');

        if (!isAuthRoute && Get.isRegistered<AuthService>()) {
          final authService = AuthService.to;
          if (authService.isLoggedIn) {
            authService.clearSession();
            Get.snackbar(
              'Sesi Berakhir',
              'Sesi login Anda telah habis. Silakan login kembali.',
              snackPosition: SnackPosition.BOTTOM,
            );
          }
        }
      }
      return response;
    });

    super.onInit();
  }

  // ─── AUTH ENDPOINTS ───
  Future<Response> postLogin(Map<String, dynamic> body) =>
      post(ApiConstants.login, body);

  Future<Response> postRegister(Map<String, dynamic> body) =>
      post(ApiConstants.register, body);

  Future<Response> postLogout(Map<String, dynamic> body) =>
      post(ApiConstants.logout, body);

  Future<Response> getMe() => get(ApiConstants.me);

  // ─── TODOS ENDPOINTS ───
  Future<Response> getTodos({
    String? status,
    String? priority,
    String? search,
  }) {
    final query = <String, String>{};
    if (status != null && status != 'all') {
      query['is_completed'] = status == 'completed' ? 'true' : 'false';
    }
    if (priority != null && priority != 'all') {
      query['priority'] = priority;
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    return get(ApiConstants.todos, query: query.isNotEmpty ? query : null);
  }

  Future<Response> postTodo(Map<String, dynamic> body) =>
      post(ApiConstants.todos, body);

  Future<Response> getTodoDetail(String id) =>
      get(ApiConstants.todoDetail(id));

  Future<Response> putTodo(String id, Map<String, dynamic> body) =>
      put(ApiConstants.todoDetail(id), body);

  Future<Response> patchToggleTodo(String id) =>
      patch(ApiConstants.todoToggle(id), {});

  Future<Response> deleteTodo(String id) =>
      delete(ApiConstants.todoDetail(id));

  /// Ekstraksi pesan error dari response backend
  String extractErrorMessage(Response response) {
    if (response.body is Map) {
      final body = response.body as Map;
      if (body['message'] != null) {
        // Cek jika ada detail errors array dari validator
        if (body['errors'] is List && (body['errors'] as List).isNotEmpty) {
          final first = (body['errors'] as List).first;
          if (first is Map && first['message'] != null) {
            return '${first['message']}';
          }
        }
        return body['message'].toString();
      }
    }
    if (response.statusText != null && response.statusText!.isNotEmpty) {
      return response.statusText!;
    }
    if (response.statusCode == null) {
      return 'Tidak dapat terhubung ke server backend (${ApiConstants.baseUrl}). Pastikan server backend sedang berjalan.';
    }
    return 'Terjadi kesalahan pada server (Status: ${response.statusCode})';
  }
}

