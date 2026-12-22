import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages forgot-password validation, Supabase reset email dispatch, and resend cooldown.
class ForgotPasswordController extends GetxController {
  ForgotPasswordController(this._authRepository);

  final AuthRepository _authRepository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();

  final RxBool isLoading = false.obs;
  final RxBool isEmailSent = false.obs;
  final RxString sentEmail = ''.obs;
  final RxInt resendCooldown = 0.obs;

  Timer? _cooldownTimer;

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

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

  Future<void> sendResetLink() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    final targetEmail = emailController.text.trim();
    isLoading.value = true;
    final result = await _authRepository.sendPasswordResetEmail(
      email: targetEmail,
    );
    isLoading.value = false;

    if (!result.success) {
      FeedbackHelper.showError('Reset Request Failed', result.message);
      return;
    }

    sentEmail.value = targetEmail;
    isEmailSent.value = true;
    _startCooldown();

    FeedbackHelper.showSuccess('Reset Link Dispatched', result.message);
  }

  Future<void> resendResetLink() async {
    if (isLoading.value || resendCooldown.value > 0) return;

    isLoading.value = true;
    final result = await _authRepository.sendPasswordResetEmail(
      email: sentEmail.value,
    );
    isLoading.value = false;

    if (!result.success) {
      FeedbackHelper.showError('Resend Failed', result.message);
      return;
    }

    _startCooldown();
    FeedbackHelper.showSuccess('Reset Link Resent', result.message);
  }

  void editEmailAddress() {
    _cooldownTimer?.cancel();
    resendCooldown.value = 0;
    isEmailSent.value = false;
  }

  void backToLogin() {
    if (Get.key.currentState?.canPop() ?? false) {
      Get.back<void>(closeOverlays: true);
      return;
    }
    Get.offNamed<void>(AppRoutes.login);
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    resendCooldown.value = 30;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCooldown.value <= 1) {
        resendCooldown.value = 0;
        timer.cancel();
      } else {
        resendCooldown.value--;
      }
    });
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    emailController.dispose();
    emailFocusNode.dispose();
    super.onClose();
  }
}
