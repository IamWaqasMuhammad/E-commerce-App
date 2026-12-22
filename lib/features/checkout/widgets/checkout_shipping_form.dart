import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/features/checkout/controller/checkout_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Shipping recipient & delivery address form section for Checkout.
class CheckoutShippingForm extends StatelessWidget {
  const CheckoutShippingForm({super.key, required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1 · SHIPPING DETAILS',
              style: AppTextStyles.semiBold14.copyWith(
                fontSize: 10,
                letterSpacing: 1.8,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.fullNameController,
              focusNode: controller.fullNameFocus,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Recipient Full Name',
                fillColor: theme.scaffoldBackgroundColor,
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 19),
              ),
              validator: (v) =>
                  controller.validateRequired(v, 'recipient name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.phoneController,
              focusNode: controller.phoneFocus,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                fillColor: theme.scaffoldBackgroundColor,
                prefixIcon: const Icon(Icons.phone_outlined, size: 19),
              ),
              validator: controller.validatePhone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.addressController,
              focusNode: controller.addressFocus,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Street Address',
                fillColor: theme.scaffoldBackgroundColor,
                prefixIcon: const Icon(Icons.location_on_outlined, size: 19),
              ),
              validator: (v) =>
                  controller.validateRequired(v, 'street address'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: controller.cityController,
                    focusNode: controller.cityFocus,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'City',
                      fillColor: theme.scaffoldBackgroundColor,
                    ),
                    validator: (v) => controller.validateRequired(v, 'city'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: controller.postalCodeController,
                    focusNode: controller.postalCodeFocus,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Postal Code',
                      fillColor: theme.scaffoldBackgroundColor,
                    ),
                    validator: (v) =>
                        controller.validateRequired(v, 'postal code'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.notesController,
              focusNode: controller.notesFocus,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Courier Instructions (Optional)',
                hintText: 'Gate code, reception drop-off...',
                fillColor: theme.scaffoldBackgroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
