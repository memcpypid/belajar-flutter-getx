import '../models/user_model.dart';
import '../providers/api_provider.dart';

class AuthRepository {
  final ApiProvider apiProvider;

  AuthRepository({required this.apiProvider});

  /// Login user ke backend
  Future<({UserModel user, String accessToken, String refreshToken})> login({
    required String email,
    required String password,
  }) async {
    final response = await apiProvider.postLogin({
      'email': email.trim(),
      'password': password,
    });

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }

    final data = response.body['data'];
    final user = UserModel.fromJson(Map<String, dynamic>.from(data['user']));
    final accessToken = data['access_token'] as String;
    final refreshToken = data['refresh_token'] as String;

    return (user: user, accessToken: accessToken, refreshToken: refreshToken);
  }

  /// Registrasi user baru ke backend
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await apiProvider.postRegister({
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }

    final data = response.body['data'];
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Logout user dan cabut refresh token di backend
  Future<void> logout(String refreshToken) async {
    try {
      await apiProvider.postLogout({'refresh_token': refreshToken});
    } catch (_) {
      // Abaikan jika network gagal saat logout, sesi lokal tetap dibersihkan
    }
  }

  /// Ambil profil user terbaru dari backend
  Future<UserModel> getProfile() async {
    final response = await apiProvider.getMe();
    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }
    final data = response.body['data'];
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }
}

