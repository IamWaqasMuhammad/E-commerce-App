import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/auth/views/login/controller/login_controller.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_labeled_field.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_note_card.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_social_button.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Client Portal Sign In screen supporting Light & Dark themes.
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTopBar(
                  onBack: controller.goBack,
                  trailingIcon: Icons.help_outline_rounded,
                  onTrailingTap: () => _showPortalHelpSheet(context),
                ),
                const SizedBox(height: 22),
                Text(
                  'CLIENT PORTAL',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 11,
                    letterSpacing: 2.0,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Welcome Back',
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to access your curated wardrobe, private trunk shows, and recent orders.',
                  style: AppTextStyles.regular14.copyWith(
                    height: 1.5,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 24),
                AuthLabeledField(
                  label: 'EMAIL ADDRESS',
                  hintText: 'name@example.com',
                  controller: controller.emailController,
                  focusNode: controller.emailFocusNode,
                  nextFocusNode: controller.passwordFocusNode,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: controller.validateEmail,
                ),
                const SizedBox(height: 16),
                Obx(
                  () => AuthLabeledField(
                    label: 'PASSWORD',
                    hintText: '••••••••••••',
                    controller: controller.passwordController,
                    focusNode: controller.passwordFocusNode,
                    prefixIcon: Icons.lock_outline_rounded,
                    textInputAction: TextInputAction.done,
                    obscureText: controller.obscurePassword.value,
                    showVisibilityToggle: true,
                    onToggleVisibility: controller.togglePasswordVisibility,
                    autofillHints: const [AutofillHints.password],
                    validator: controller.validatePassword,
                    onSubmitted: controller.signIn,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(
                      () => InkWell(
                        onTap: () => controller.toggleRememberMe(
                          !controller.rememberMe.value,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: controller.rememberMe.value,
                                onChanged: controller.toggleRememberMe,
                                activeColor: colorScheme.primary,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Remember me',
                              style: AppTextStyles.regular14.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: controller.goToForgotPassword,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot password?',
                        style: AppTextStyles.semiBold14.copyWith(
                          color: colorScheme.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Obx(() {
                  final busy =
                      controller.isLoading.value ||
                      controller.isSocialLoading.value;
                  return ElevatedButton(
                    onPressed: busy ? null : controller.signIn,
                    child: controller.isLoading.value
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : Text(
                            'SIGN IN',
                            style: AppTextStyles.semiBold16.copyWith(
                              letterSpacing: 1.4,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                  );
                }),
                const SizedBox(height: 22),
                const AuthDivider(),
                const SizedBox(height: 18),
                Obx(
                  () => AuthSocialButton(
                    label: 'Continue with Google',
                    isDisabled:
                        controller.isLoading.value ||
                        controller.isSocialLoading.value,
                    onPressed: controller.signInWithGoogle,
                  ),
                ),
                const SizedBox(height: 20),
                const AuthNoteCard(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Personal Styling Profile',
                  subtitle:
                      'Sign in to resume saved sizing and atelier fitting notes',
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don’t have an account? ',
                      style: AppTextStyles.regular14.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: controller.goToRegister,
                      child: Text(
                        'Sign Up',
                        style: AppTextStyles.semiBold14.copyWith(
                          color: colorScheme.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPortalHelpSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ATELIER CONCIERGE',
              style: AppTextStyles.semiBold14.copyWith(
                fontSize: 11,
                letterSpacing: 1.8,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Client Portal Assistance',
              style: AppTextStyles.bold20.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Sign in with your registered email or Google account. If you forgot your password, use Forgot password? to request a reset link.',
              style: AppTextStyles.regular14.copyWith(
                height: 1.5,
                color: secondaryTextColor,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('GOT IT'),
            ),
          ],
        ),
      ),
    );
  }
}
