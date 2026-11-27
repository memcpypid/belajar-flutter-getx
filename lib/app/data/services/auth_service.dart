import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/user_model.dart';
import '../../routes/app_pages.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find();

  static const String _keyToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUser = 'auth_user';

  late GetStorage _storage;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxString token = ''.obs;
  final RxString refreshToken = ''.obs;

  bool get isLoggedIn => token.value.isNotEmpty;

  Future<AuthService> init() async {
    _storage = GetStorage();
    token.value = _storage.read<String>(_keyToken) ?? '';
    refreshToken.value = _storage.read<String>(_keyRefreshToken) ?? '';

    final userMap = _storage.read<Map>(_keyUser);
    if (userMap != null) {
      try {
        currentUser.value = UserModel.fromJson(Map<String, dynamic>.from(userMap));
      } catch (_) {
        currentUser.value = null;
      }
    }
    return this;
  }

  Future<void> saveSession({
    required String accessToken,
    required String newRefreshToken,
    required UserModel user,
  }) async {
    token.value = accessToken;
    refreshToken.value = newRefreshToken;
    currentUser.value = user;

    await _storage.write(_keyToken, accessToken);
    await _storage.write(_keyRefreshToken, newRefreshToken);
    await _storage.write(_keyUser, user.toJson());
  }

  Future<void> clearSession() async {
    token.value = '';
    refreshToken.value = '';
    currentUser.value = null;

    await _storage.remove(_keyToken);
    await _storage.remove(_keyRefreshToken);
    await _storage.remove(_keyUser);

    Get.offAllNamed(Routes.LOGIN);
  }
}

