import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_text_style.dart';
import 'package:e_commerce_app/core/constants/catalog_constants.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/profile/repository/profile_photo_picker.dart';
import 'package:e_commerce_app/features/profile/repository/profile_repository.dart';
import 'package:e_commerce_app/features/profile/widgets/profile_support_faq.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Manages customer profile details, theme shortcut, order history, and account navigation.
class ProfileController extends GetxController {
  ProfileController(
    this._repository,
    this._store, {
    ProfilePhotoPicker photoPicker = const ProfilePhotoPicker(),
  }) : _photoPicker = photoPicker;

  final ProfileRepository _repository;
  final AppStoreService _store;
  final ProfilePhotoPicker _photoPicker;

  final GlobalKey<FormState> editFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  final Rx<ViewState> viewState = ViewState.loading.obs;
  final RxBool isSavingProfile = false.obs;
  final RxBool isUploadingPhoto = false.obs;
  final Rxn<Uint8List> _photoBytes = Rxn<Uint8List>();
  String? _photoOwner;
  int _photoRevision = 0;

  Rx<UserModel> get user => _store.userProfile;
  bool get canPickPhoto => _photoPicker.isSupported && user.value.id.isNotEmpty;
  Uint8List? get profilePhoto {
    final bytes = _photoBytes.value;
    return _photoOwner == user.value.id ? bytes : null;
  }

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
      unawaited(_refreshPhoto());
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  Future<void> refreshProfile() async {
    try {
      await _repository.fetchProfile();
      await _repository.fetchOrders();
      viewState.value = ViewState.data;
      await _refreshPhoto();
    } catch (_) {
      viewState.value = ViewState.error;
    }
  }

  void retryLoad() {
    loadProfile();
  }

  Future<void> _refreshPhoto() async {
    final account = user.value.id;
    final revision = ++_photoRevision;
    try {
      final bytes = await _repository.fetchProfilePhoto(account);
      if (!isClosed && user.value.id == account && revision == _photoRevision) {
        _photoOwner = account;
        _photoBytes.value = bytes;
      }
    } catch (_) {
      // Keep the last image or initials when Storage is temporarily unavailable.
    }
  }

  Future<void> changeProfilePhoto() async {
    if (!canPickPhoto || isUploadingPhoto.value) return;
    final account = user.value.id;
    isUploadingPhoto.value = true;
    try {
      final bytes = await _photoPicker.pick();
      if (bytes == null || isClosed || user.value.id != account) return;
      await _repository.uploadProfilePhoto(account, bytes);
      if (isClosed || user.value.id != account) return;
      _photoRevision++;
      _photoOwner = account;
      _photoBytes.value = bytes;
      FeedbackHelper.showSuccess(
        'Profile Photo Updated',
        'Your new profile photo has been saved.',
      );
    } catch (_) {
      if (!isClosed && user.value.id == account) {
        FeedbackHelper.showError(
          'Could Not Update Profile Photo',
          'Please check your connection or choose another photo, then try again.',
        );
      }
    } finally {
      if (!isClosed) isUploadingPhoto.value = false;
    }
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

  void openSupportInfo() {
    FeedbackHelper.showCustomDialog(
      eyebrow: 'CUSTOMER CARE',
      title: 'help_support'.tr,
      icon: Icons.support_agent_outlined,
      content: const ProfileSupportFaq(),
      actions: [
        Expanded(
          child: TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('Close'),
          ),
        ),
      ],
    );
  }

  void openEditProfileDialog() {
    final current = user.value;
    nameController.text = current.name;
    phoneController.text = current.phone;
    locationController.text = current.location;

    FeedbackHelper.showCustomDialog(
      eyebrow: 'PROFILE DETAILS',
      title: 'Edit Profile',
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
            onPressed: () {
              if (!isSavingProfile.value) Get.back<void>();
            },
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
    if (isSavingProfile.value) return;
    if (!(editFormKey.currentState?.validate() ?? false)) return;
    isSavingProfile.value = true;
    try {
      await _repository.updateProfile(
        name: nameController.text,
        phone: phoneController.text,
        location: locationController.text,
      );
      if (isClosed) return;
      if (Get.isDialogOpen ?? false) Get.back<void>();
      FeedbackHelper.showSuccess(
        'Profile Updated',
        'Your profile details have been saved.',
      );
    } catch (_) {
      if (!isClosed) {
        FeedbackHelper.showError(
          'Profile Update Failed',
          'Could not save your details. Please try again.',
        );
      }
    } finally {
      isSavingProfile.value = false;
    }
  }

  void viewOrderDetails(OrderModel order) {
    FeedbackHelper.showCustomDialog(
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
    FeedbackHelper.showConfirmDialog(
      eyebrow: 'ACCOUNT SESSION',
      title: 'Sign Out',
      message:
          'Sign out of Zayra? Your saved wishlist and bag remain ready for your return.',
      icon: Icons.logout_rounded,
      cancelLabel: 'STAY',
      confirmLabel: 'SIGN OUT',
      isDestructive: true,
      onConfirm: () async {
        try {
          await _repository.signOut();
          if (!isClosed) Get.offAllNamed<void>(AppRoutes.login);
        } catch (_) {
          FeedbackHelper.showError(
            'Sign Out Failed',
            'Please try signing out again.',
          );
        }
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
