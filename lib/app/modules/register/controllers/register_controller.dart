import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class RegisterController extends GetxController {
  final AuthRepository authRepository;

  RegisterController({required this.authRepository});

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isPasswordHidden = true.obs;
  final RxBool isConfirmPasswordHidden = true.obs;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.value = !isConfirmPasswordHidden.value;
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();

    isLoading.value = true;
    final email = emailController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();

    try {
      // 1. Panggil API Register
      await authRepository.register(
        name: name,
        email: email,
        password: password,
      );

      // 2. Langsung otomatis login untuk UX yang mulus
      try {
        final result = await authRepository.login(
          email: email,
          password: password,
        );

        await AuthService.to.saveSession(
          accessToken: result.accessToken,
          newRefreshToken: result.refreshToken,
          user: result.user,
        );

        Get.snackbar(
          'Akun Berhasil Dibuat',
          'Selamat datang di Todo App, $name!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.cardBg,
          colorText: AppColors.textPrimary,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        );

        Get.offAllNamed(Routes.HOME);
        return;
      } catch (_) {
        // Jika auto-login tidak langsung berhasil, arahkan ke layar Login
        Get.snackbar(
          'Registrasi Berhasil',
          'Akun berhasil dibuat. Silakan login dengan email Anda.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.cardBg,
          colorText: AppColors.textPrimary,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        );
        Get.offNamed(Routes.LOGIN);
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Gagal Mendaftar',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.high.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() {
    Get.offNamed(Routes.LOGIN);
  }
}
