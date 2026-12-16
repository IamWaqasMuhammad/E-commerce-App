import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/auth/views/forgot_password/controller/forgot_password_controller.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_labeled_field.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_note_card.dart';
import 'package:e_commerce_app/features/auth/widgets/auth_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Account Recovery / Forgot Password screen supporting Light & Dark themes.
class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthTopBar(
                onBack: controller.backToLogin,
                centerLabel: 'AURELIA • ATELIER',
              ),
              const SizedBox(height: 24),
              Obx(
                () => controller.isEmailSent.value
                    ? _ResetSentConfirmation(
                        controller: controller,
                        secondaryTextColor: secondaryTextColor,
                      )
                    : _ResetRequestForm(
                        controller: controller,
                        secondaryTextColor: secondaryTextColor,
                      ),
              ),
              const SizedBox(height: 24),
              const AuthNoteCard(
                icon: Icons.support_agent_outlined,
                title: 'Concierge Assistance',
                subtitle:
                    'Check your spam folder or contact salon support if you no longer have access to this address.',
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Remember your password? ',
                    style: AppTextStyles.regular14.copyWith(
                      color: secondaryTextColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: controller.backToLogin,
                    child: Text(
                      'Sign In',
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
    );
  }
}

class _ResetRequestForm extends StatelessWidget {
  const _ResetRequestForm({
    required this.controller,
    required this.secondaryTextColor,
  });

  final ForgotPasswordController controller;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACCOUNT RECOVERY',
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 11,
              letterSpacing: 2.0,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Forgot Password?',
            style: AppTextStyles.bold24.copyWith(color: colorScheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter the email address associated with your atelier account and we will send a verification link to reset your password.',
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
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            validator: controller.validateEmail,
            onSubmitted: controller.sendResetLink,
          ),
          const SizedBox(height: 22),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isLoading.value
                  ? null
                  : controller.sendResetLink,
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
                          'SEND RESET LINK',
                          style: AppTextStyles.semiBold16.copyWith(
                            letterSpacing: 1.2,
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
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetSentConfirmation extends StatelessWidget {
  const _ResetSentConfirmation({
    required this.controller,
    required this.secondaryTextColor,
  });

  final ForgotPasswordController controller;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final badgeBackground = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight;
    final successColor = isDark
        ? AppColors.successDark
        : AppColors.successLight;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: badgeBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 28,
              color: successColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'RESET LINK DISPATCHED',
            style: AppTextStyles.semiBold14.copyWith(
              fontSize: 11,
              letterSpacing: 1.8,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Check Your Inbox',
            textAlign: TextAlign.center,
            style: AppTextStyles.bold24.copyWith(color: colorScheme.onSurface),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Text(
              'We have prepared password recovery instructions for ${controller.sentEmail.value}.',
              textAlign: TextAlign.center,
              style: AppTextStyles.regular14.copyWith(
                height: 1.5,
                color: secondaryTextColor,
              ),
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: controller.backToLogin,
            child: Text(
              'BACK TO SIGN IN',
              style: AppTextStyles.semiBold16.copyWith(
                letterSpacing: 1.2,
                color: colorScheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final cooldown = controller.resendCooldown.value;
            final isBusy = controller.isLoading.value;
            return OutlinedButton(
              onPressed: (isBusy || cooldown > 0)
                  ? null
                  : controller.resendResetLink,
              child: Text(
                cooldown > 0
                    ? 'Resend Link in ${cooldown}s'
                    : 'Resend Reset Link',
              ),
            );
          }),
          const SizedBox(height: 10),
          TextButton(
            onPressed: controller.editEmailAddress,
            child: Text(
              'Use a different email address',
              style: AppTextStyles.medium14.copyWith(
                color: colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
