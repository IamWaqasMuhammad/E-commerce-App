import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/widgets/atelier_app_header.dart';
import 'package:e_commerce_app/core/widgets/atelier_state_view.dart';
import 'package:e_commerce_app/features/settings/controller/settings_controller.dart';
import 'package:e_commerce_app/features/settings/widgets/settings_section_card.dart';
import 'package:e_commerce_app/features/settings/widgets/settings_theme_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// App Settings screen covering Appearance, Notifications, Regional, Security, and Reset.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtelierAppHeader(
                showBackButton: true,
                trailingIcon: Icons.person_outline_rounded,
                onTrailingTap: () => Get.back<void>(),
              ),
              const SizedBox(height: 18),
              Text(
                'PREFERENCES & CONTROLS',
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.8,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              Obx(() {
                controller.selectedLanguage.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'settings_title'.tr,
                      style: AppTextStyles.bold24.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'settings_subtitle'.tr,
                      style: AppTextStyles.regular14.copyWith(
                        height: 1.45,
                        color: secondaryColor,
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 20),
              Obx(() => _buildBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    controller.selectedLanguage.value;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    switch (controller.viewState.value) {
      case ViewState.loading:
        return const AtelierLoadingBlock(
          label: 'LOADING PREFERENCES...',
          style: AtelierLoadingStyle.list,
        );
      case ViewState.error:
        return AtelierStateCard(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Settings',
          subtitle: 'Could not read your preferences right now.',
          actionLabel: 'RETRY',
          onAction: controller.retryLoad,
          isError: true,
        );
      case ViewState.empty:
        return AtelierStateCard(
          icon: Icons.tune_rounded,
          title: 'No Preferences Configured',
          subtitle: 'Restore default Aurelia Studio preferences.',
          actionLabel: 'RESTORE DEFAULTS',
          onAction: controller.resetToDefaults,
        );
      case ViewState.data:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSectionCard(
              eyebrow: 'appearance'.tr,
              children: [
                Obx(
                  () => SettingsThemeSelector(
                    selectedMode: controller.themeMode.value,
                    onModeChanged: controller.setThemeMode,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SettingsSectionCard(
              eyebrow: 'notifications'.tr,
              children: [
                Obx(
                  () => SwitchListTile.adaptive(
                    value: controller.pushNotifications.value,
                    onChanged: controller.togglePushNotifications,
                    title: Text(
                      'push_notifications'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'push_notifications_sub'.tr,
                      style: AppTextStyles.regular12,
                    ),
                    activeThumbColor: colorScheme.primary,
                  ),
                ),
                Obx(
                  () => SwitchListTile.adaptive(
                    value: controller.orderUpdates.value,
                    onChanged: controller.toggleOrderUpdates,
                    title: Text(
                      'order_alerts'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'order_alerts_sub'.tr,
                      style: AppTextStyles.regular12,
                    ),
                    activeThumbColor: colorScheme.primary,
                  ),
                ),
                Obx(
                  () => SwitchListTile.adaptive(
                    value: controller.privateSalesAlerts.value,
                    onChanged: controller.togglePrivateSales,
                    title: Text(
                      'private_archive_access'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'private_archive_sub'.tr,
                      style: AppTextStyles.regular12,
                    ),
                    activeThumbColor: colorScheme.primary,
                  ),
                ),
                Obx(
                  () => SwitchListTile.adaptive(
                    value: controller.editorialNewsletter.value,
                    onChanged: controller.toggleNewsletter,
                    title: Text(
                      'editorial_journal'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'editorial_journal_sub'.tr,
                      style: AppTextStyles.regular12,
                    ),
                    activeThumbColor: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SettingsSectionCard(
              eyebrow: 'regional_currency'.tr,
              children: [
                Obx(
                  () => ListTile(
                    onTap: controller.openLanguagePicker,
                    leading: Icon(
                      Icons.language_rounded,
                      color: colorScheme.onSurface,
                    ),
                    title: Text(
                      'language'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: Text(
                            controller.selectedLanguage.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.regular12.copyWith(
                              color: secondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: secondaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                Obx(
                  () => ListTile(
                    onTap: controller.openCurrencyPicker,
                    leading: Icon(
                      Icons.payments_outlined,
                      color: colorScheme.onSurface,
                    ),
                    title: Text(
                      'display_currency'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: Text(
                            controller.selectedCurrency.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.regular12.copyWith(
                              color: secondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: secondaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SettingsSectionCard(
              eyebrow: 'privacy_security'.tr,
              children: [
                Obx(
                  () => SwitchListTile.adaptive(
                    value: controller.biometricLock.value,
                    onChanged: controller.toggleBiometricLock,
                    title: Text(
                      'biometric_lock'.tr,
                      style: AppTextStyles.medium14.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'biometric_lock_sub'.tr,
                      style: AppTextStyles.regular12,
                    ),
                    activeThumbColor: colorScheme.primary,
                  ),
                ),
                ListTile(
                  onTap: controller.openChangePassword,
                  leading: Icon(
                    Icons.lock_reset_rounded,
                    color: colorScheme.onSurface,
                  ),
                  title: Text(
                    'reset_password'.tr,
                    style: AppTextStyles.medium14.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: secondaryColor,
                  ),
                ),
                ListTile(
                  onTap: controller.clearCache,
                  leading: Icon(
                    Icons.cleaning_services_outlined,
                    color: colorScheme.onSurface,
                  ),
                  title: Text(
                    'clear_cache'.tr,
                    style: AppTextStyles.medium14.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SettingsSectionCard(
              eyebrow: 'about_reset'.tr,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: colorScheme.onSurface,
                  ),
                  title: Text(
                    'studio_version'.tr,
                    style: AppTextStyles.medium14.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  trailing: Text(
                    '1.0.0',
                    style: AppTextStyles.regular12.copyWith(
                      color: secondaryColor,
                    ),
                  ),
                ),
                ListTile(
                  onTap: controller.resetToDefaults,
                  leading: Icon(Icons.restart_alt_rounded, color: errorColor),
                  title: Text(
                    'reset_preferences'.tr,
                    style: AppTextStyles.medium14.copyWith(color: errorColor),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }
}
