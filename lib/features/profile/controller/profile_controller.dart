import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/atelier_feedback.dart';
import 'package:e_commerce_app/features/profile/repository/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Manages customer profile details, theme shortcut, order history, and account navigation.
class ProfileController extends GetxController {
  ProfileController(this._repository, this._store);

  final ProfileRepository _repository;
  final AtelierStoreService _store;

  final GlobalKey<FormState> editFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxBool isSavingProfile = false.obs;

  Rx<UserModel> get user => _store.userProfile;
  RxList<OrderModel> get orders => _store.orders;
  int get wishlistCount => _store.wishlistItems.length;
  int get cartBadgeCount => _store.cartTotalQuantity;
  Rx<ThemeMode> get themeMode => _store.themeMode;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    viewState.value = ViewState.loading;
    try {
      await _repository.fetchProfile();
      await _repository.fetchOrders();
      viewState.value = ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  Future<void> refreshProfile() async {
    try {
      await _repository.fetchProfile();
      await _repository.fetchOrders();
      viewState.value = ViewState.data;
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadProfile();
  }

  void toggleDarkMode(bool useDark) {
    _store.setThemeMode(useDark ? ThemeMode.dark : ThemeMode.light);
  }

  void openSettings() {
    Get.toNamed<void>(AppRoutes.settings);
  }

  void openOrderHistory() {
    Get.toNamed<void>(AppRoutes.orderHistory);
  }

  void openWishlist() {
    Get.offNamed<void>(AppRoutes.wishlist);
  }

  void openCart() {
    Get.offNamed<void>(AppRoutes.cart);
  }

  void openConciergeInfo() {
    AtelierFeedback.showInfo(
      'Atelier Concierge',
      'Private stylist & alterations support is available Mon–Sat, 09:00–19:00 CET.',
    );
  }

  void openEditProfileDialog() {
    final current = user.value;
    nameController.text = current.name;
    phoneController.text = current.phone;
    locationController.text = current.location;

    AtelierFeedback.showCustomDialog(
      eyebrow: 'CLIENT IDENTITY',
      title: 'Edit Atelier Profile',
      icon: Icons.edit_outlined,
      content: Form(
        key: editFormKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter your name.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Default Delivery Address',
              ),
            ),
          ],
        ),
      ),
      actions: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Get.back<void>(),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('CANCEL'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Obx(
            () => ElevatedButton(
              onPressed: isSavingProfile.value ? null : saveProfileChanges,
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
              child: isSavingProfile.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('SAVE'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> saveProfileChanges() async {
    if (!(editFormKey.currentState?.validate() ?? false)) return;
    isSavingProfile.value = true;
    await _repository.updateProfile(
      name: nameController.text,
      phone: phoneController.text,
      location: locationController.text,
    );
    isSavingProfile.value = false;
    Get.back<void>();
    AtelierFeedback.showSuccess(
      'Profile Updated',
      'Your atelier profile details have been saved.',
    );
  }

  void viewOrderDetails(OrderModel order) {
    AtelierFeedback.showCustomDialog(
      eyebrow: 'ORDER SUMMARY',
      title: order.id,
      icon: Icons.receipt_long_outlined,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OrderInfoLine(label: 'Date', value: order.dateLabel),
          const SizedBox(height: 8),
          _OrderInfoLine(label: 'Status', value: order.status),
          const SizedBox(height: 8),
          _OrderInfoLine(label: 'Items', value: '${order.itemCount} pieces'),
          const SizedBox(height: 8),
          _OrderInfoLine(label: 'Payment', value: order.paymentMethod),
          const SizedBox(height: 8),
          _OrderInfoLine(label: 'Delivery', value: order.shippingAddress),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order Total', style: AppTextStyles.semiBold14),
              Text(
                _store.formatPrice(order.total),
                style: AppTextStyles.bold20.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => Get.back<void>(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('CLOSE'),
          ),
        ),
      ],
    );
  }

  void confirmSignOut() {
    AtelierFeedback.showConfirmDialog(
      eyebrow: 'ACCOUNT SESSION',
      title: 'Sign Out',
      message:
          'Sign out of Aurelia Studio? Your saved wishlist and bag remain ready for your return.',
      icon: Icons.logout_rounded,
      cancelLabel: 'STAY',
      confirmLabel: 'SIGN OUT',
      isDestructive: true,
      onConfirm: () async {
        await _repository.signOut();
        Get.offAllNamed<void>(AppRoutes.login);
      },
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    locationController.dispose();
    super.onClose();
  }
}

class _OrderInfoLine extends StatelessWidget {
  const _OrderInfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text('$label:', style: AppTextStyles.medium12),
        ),
        Expanded(child: Text(value, style: AppTextStyles.regular14)),
      ],
    );
  }
}
