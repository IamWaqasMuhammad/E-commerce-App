import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages login validation, remembered email loading, and Supabase Email/Google sign-in.
class LoginController extends GetxController {
  LoginController(this._authRepository, this._storageService);

  final AuthRepository _authRepository;
  final StorageService _storageService;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  final RxBool obscurePassword = true.obs;
  final RxBool rememberMe = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSocialLoading = false.obs;

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  @override
  void onInit() {
    super.onInit();
    _restoreLoginPreferences();
  }

  Future<void> _restoreLoginPreferences() async {
    rememberMe.value = await _storageService.getRememberMe();
    final savedEmail = await _storageService.getSavedEmail();
    if (rememberMe.value && savedEmail != null && savedEmail.isNotEmpty) {
      emailController.text = savedEmail;
    }
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  String? validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password.';
    }
    if (raw.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  Future<void> signIn() async {
    if (isLoading.value || isSocialLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    final email = emailController.text;
    isLoading.value = true;
    final result = await _authRepository.signInWithEmail(
      email: email,
      password: passwordController.text,
    );
    isLoading.value = false;

    if (!result.success) {
      FeedbackHelper.showError('Sign In Failed', result.message);
      return;
    }

    await _storageService.saveLoginPreference(
      rememberMe: rememberMe.value,
      email: email,
    );
    await _storageService.setOnboardingCompleted(true);

    if (isClosed || Get.currentRoute == AppRoutes.home) return;
    FeedbackHelper.showSuccess('Welcome Back', result.message);
    Get.offAllNamed<void>(AppRoutes.home);
  }

  Future<void> signInWithGoogle() async {
    if (isLoading.value || isSocialLoading.value) return;

    isSocialLoading.value = true;
    final result = await _authRepository.signInWithGoogle();
    isSocialLoading.value = false;

    if (isClosed) return;
    if (result.isCancelled) {
      FeedbackHelper.showInfo('Google Sign-In', result.message);
      return;
    }
    if (!result.success) {
      FeedbackHelper.showError('Google Sign-In Failed', result.message);
      return;
    }

    if (!_authRepository.hasActiveSession()) {
      FeedbackHelper.showInfo('Google Sign-In', result.message);
      return;
    }
    await _storageService.setOnboardingCompleted(true);
    if (isClosed) return;
    FeedbackHelper.showSuccess('Welcome Back', result.message);
    if (Get.currentRoute != AppRoutes.home) {
      Get.offAllNamed<void>(AppRoutes.home);
    }
  }

  void goToForgotPassword() {
    Get.toNamed<void>(AppRoutes.forgotPassword);
  }

  void goToRegister() {
    Get.toNamed<void>(AppRoutes.register);
  }

  void goBack() {
    if (Get.key.currentState?.canPop() ?? false) {
      Get.back<void>(closeOverlays: true);
      return;
    }
    Get.offAllNamed<void>(AppRoutes.onboarding);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }
}
