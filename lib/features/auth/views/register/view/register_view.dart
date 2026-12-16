import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/auth/views/register/controller/register_controller.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_labeled_field.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_note_card.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_social_button.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_top_bar.dart';
import 'package:e_commerce_app/features/auth/widgets/password_strength_indicator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Membership Concierge Sign Up screen supporting Light & Dark themes.
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final successColor = isDark
        ? AppColors.successDark
        : AppColors.successLight;
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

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
                  onBack: controller.goToLogin,
                  centerLabel: 'AURELIA • ATELIER',
                  trailingText: '04/04',
                ),
                const SizedBox(height: 22),
                Text(
                  'MEMBERSHIP CONCIERGE',
                  style: AppTextStyles.semiBold14.copyWith(
                    fontSize: 11,
                    letterSpacing: 2.0,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Create Account',
                  style: AppTextStyles.bold24.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Join Aurelia Studio for bespoke recommendations, seasonal archives, and private salon access.',
                  style: AppTextStyles.regular14.copyWith(
                    height: 1.5,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 22),
                AuthLabeledField(
                  label: 'FULL NAME',
                  hintText: 'Elena Rostova',
                  controller: controller.fullNameController,
                  focusNode: controller.fullNameFocusNode,
                  nextFocusNode: controller.emailFocusNode,
                  prefixIcon: Icons.person_outline_rounded,
                  autofillHints: const [AutofillHints.name],
                  validator: controller.validateFullName,
                ),
                const SizedBox(height: 16),
                AuthLabeledField(
                  label: 'EMAIL ADDRESS',
                  hintText: 'elena.rostova@fashion.com',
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
                    label: 'PASSWORD (MIN. 8 CHARACTERS)',
                    hintText: '••••••••••••',
                    controller: controller.passwordController,
                    focusNode: controller.passwordFocusNode,
                    nextFocusNode: controller.confirmPasswordFocusNode,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: controller.obscurePassword.value,
                    showVisibilityToggle: true,
                    onToggleVisibility: controller.togglePasswordVisibility,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: controller.validatePassword,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(
                  () => PasswordStrengthIndicator(
                    strength: controller.passwordStrength.value,
                    label: controller.strengthLabel,
                  ),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => AuthLabeledField(
                    label: 'CONFIRM PASSWORD',
                    hintText: '••••••••••••',
                    controller: controller.confirmPasswordController,
                    focusNode: controller.confirmPasswordFocusNode,
                    prefixIcon: Icons.lock_outline_rounded,
                    textInputAction: TextInputAction.done,
                    obscureText: controller.obscureConfirmPassword.value,
                    showVisibilityToggle: true,
                    onToggleVisibility:
                        controller.toggleConfirmPasswordVisibility,
                    validator: controller.validateConfirmPassword,
                    onSubmitted: controller.createAccount,
                  ),
                ),
                const SizedBox(height: 6),
                Obx(() {
                  if (!controller.hasConfirmInput) {
                    return const SizedBox.shrink();
                  }
                  final matched = controller.passwordsMatch;
                  return Text(
                    matched
                        ? 'Passwords seamlessly match'
                        : 'Passwords do not match yet',
                    style: AppTextStyles.medium12.copyWith(
                      color: matched ? successColor : errorColor,
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Obx(
                  () => InkWell(
                    onTap: () => controller.toggleAgreeToTerms(
                      !controller.agreeToTerms.value,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: controller.agreeToTerms.value,
                            onChanged: controller.toggleAgreeToTerms,
                            activeColor: colorScheme.primary,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'I agree to the Terms of Service & Privacy Policy, including atelier drop communications.',
                            style: AppTextStyles.regular12.copyWith(
                              height: 1.45,
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Obx(() {
                  final busy =
                      controller.isLoading.value ||
                      controller.isSocialLoading.value;
                  return ElevatedButton(
                    onPressed: busy ? null : controller.createAccount,
                    child: controller.isLoading.value
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Create Account',
                                style: AppTextStyles.semiBold16.copyWith(
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: colorScheme.onPrimary,
                              ),
                            ],
                          ),
                  );
                }),
                const SizedBox(height: 22),
                const AuthDivider(),
                const SizedBox(height: 18),
                Obx(
                  () => AuthSocialButton(
                    label: 'Sign up with Google',
                    isDisabled:
                        controller.isLoading.value ||
                        controller.isSocialLoading.value,
                    onPressed: controller.signUpWithGoogle,
                  ),
                ),
                const SizedBox(height: 20),
                const AuthNoteCard(
                  icon: Icons.verified_outlined,
                  title: 'THE ROW • LEMAIRE • TOTÊME',
                  subtitle:
                      'Guaranteed private access to rare capsule archives',
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already a member? ',
                      style: AppTextStyles.regular14.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: controller.goToLogin,
                      child: Text(
                        'SIGN IN',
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
}
