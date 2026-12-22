import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages sign-up validation, live password strength/match checks, and Supabase Email/Google registration.
class RegisterController extends GetxController {
  RegisterController(this._authRepository);

  final AuthRepository _authRepository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final FocusNode fullNameFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  final FocusNode confirmPasswordFocusNode = FocusNode();

  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxBool agreeToTerms = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSocialLoading = false.obs;

  final RxInt passwordStrength = 0.obs;
  final RxString passwordText = ''.obs;
  final RxString confirmPasswordText = ''.obs;

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  @override
  void onInit() {
    super.onInit();
    passwordController.addListener(_onPasswordChanged);
    confirmPasswordController.addListener(_onConfirmPasswordChanged);
  }

  void _onPasswordChanged() {
    final text = passwordController.text;
    passwordText.value = text;
    passwordStrength.value = _computeStrength(text);
  }

  void _onConfirmPasswordChanged() {
    confirmPasswordText.value = confirmPasswordController.text;
  }

  int _computeStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score.clamp(1, 4);
  }

  String get strengthLabel => switch (passwordStrength.value) {
    0 => 'Enter at least 8 characters',
    1 => 'Weak',
    2 => 'Fair',
    3 => 'Good',
    _ => 'Strong',
  };

  bool get hasConfirmInput => confirmPasswordText.value.isNotEmpty;

  bool get passwordsMatch =>
      hasConfirmInput && passwordText.value == confirmPasswordText.value;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  void toggleAgreeToTerms(bool? value) {
    agreeToTerms.value = value ?? false;
  }

  String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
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
      return 'Please create a password.';
    }
    if (raw.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password.';
    }
    if (raw != passwordController.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  Future<void> createAccount() async {
    if (isLoading.value || isSocialLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (!agreeToTerms.value) {
      FeedbackHelper.showError(
        'Terms Required',
        'Please accept the Terms of Service & Privacy Policy to continue.',
      );
      return;
    }

    isLoading.value = true;
    final result = await _authRepository.signUpWithEmail(
      fullName: fullNameController.text,
      email: emailController.text,
      password: passwordController.text,
    );
    isLoading.value = false;

    if (!result.success) {
      FeedbackHelper.showError('Sign Up Failed', result.message);
      return;
    }

    await StorageService.to.setOnboardingCompleted(true);
    if (isClosed) return;

    if (result.requiresEmailConfirmation) {
      FeedbackHelper.showInfo('Confirm Your Email', result.message);
      goToLogin();
      return;
    }

    FeedbackHelper.showSuccess('Account Created', result.message);
    if (Get.currentRoute != AppRoutes.home) {
      Get.offAllNamed<void>(AppRoutes.home);
    }
  }

  Future<void> signUpWithGoogle() async {
    if (isLoading.value || isSocialLoading.value) return;

    if (!agreeToTerms.value) {
      FeedbackHelper.showError(
        'Terms Required',
        'Please accept the Terms of Service & Privacy Policy to continue.',
      );
      return;
    }
    isSocialLoading.value = true;
    final result = await _authRepository.signInWithGoogle();
    isSocialLoading.value = false;

    if (isClosed) return;
    if (result.isCancelled) {
      FeedbackHelper.showInfo('Google Sign-Up', result.message);
      return;
    }
    if (!result.success) {
      FeedbackHelper.showError('Google Sign-Up Failed', result.message);
      return;
    }

    if (!_authRepository.hasActiveSession()) {
      FeedbackHelper.showInfo('Google Sign-Up', result.message);
      return;
    }
    await StorageService.to.setOnboardingCompleted(true);
    if (isClosed) return;
    FeedbackHelper.showSuccess('Google Account', result.message);
    if (Get.currentRoute != AppRoutes.home) {
      Get.offAllNamed<void>(AppRoutes.home);
    }
  }

  void goToLogin() {
    if (Get.key.currentState?.canPop() ?? false) {
      Get.back<void>(closeOverlays: true);
      return;
    }
    Get.offNamed<void>(AppRoutes.login);
  }

  @override
  void onClose() {
    passwordController.removeListener(_onPasswordChanged);
    confirmPasswordController.removeListener(_onConfirmPasswordChanged);
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fullNameFocusNode.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    confirmPasswordFocusNode.dispose();
    super.onClose();
  }
}
