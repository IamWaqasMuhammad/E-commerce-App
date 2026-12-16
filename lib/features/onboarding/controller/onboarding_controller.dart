import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Immutable presentation data for a single onboarding slide.
class OnboardingSlideData {
  const OnboardingSlideData({
    required this.imagePath,
    required this.editionLabel,
    required this.pillLabel,
    required this.title,
    required this.subtitle,
  });

  final String imagePath;
  final String editionLabel;
  final String pillLabel;
  final String title;
  final String subtitle;
}

/// Manages onboarding slide pagination, feature chip selection, and navigation.
class OnboardingController extends GetxController {
  OnboardingController(this._storageService);

  final StorageService _storageService;

  late final PageController pageController;

  final RxInt currentPage = 0.obs;
  final RxInt selectedFeatureIndex = 1.obs;

  static const List<String> atelierHighlights = <String>[
    'BESPOKE FIT',
    'RAW LINEN',
    'CIRCULAR TRACE',
  ];

  static const List<OnboardingSlideData> slides = <OnboardingSlideData>[
    OnboardingSlideData(
      imagePath: 'assets/images/onboarding_1.jpg',
      editionLabel: 'ED. 04 / AUTUMN',
      pillLabel: 'ATELIER CAPSULE SERIES',
      title: 'Refined Modernity in Every Thread',
      subtitle:
          'Discover curated seasonal capsule wardrobes crafted with architectural precision and sustainable Italian cashmere.',
    ),
    OnboardingSlideData(
      imagePath: 'assets/images/onboarding_2.jpg',
      editionLabel: 'ED. 04 / EDITORIAL',
      pillLabel: 'SILHOUETTE & FORM',
      title: 'Effortless Tailoring for Every Season',
      subtitle:
          'Timeless outerwear, sculptural knitwear, and considered accessories designed to move seamlessly from day to evening.',
    ),
    OnboardingSlideData(
      imagePath: 'assets/images/onboarding_3.jpg',
      editionLabel: 'ED. 04 / SALON',
      pillLabel: 'PRIVATE CONCIERGE',
      title: 'Curated Wardrobe, Delivered to You',
      subtitle:
          'Enjoy personalized sizing guidance, priority archive drops, and seamless delivery straight from our Paris & Milan ateliers.',
    ),
  ];

  bool get isLastPage => currentPage.value == slides.length - 1;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void selectFeature(int index) {
    selectedFeatureIndex.value = index;
  }

  void nextOrExplore() {
    if (!isLastPage) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    goToLogin();
  }

  void skipOnboarding() {
    goToLogin();
  }

  Future<void> goToLogin() async {
    await _storageService.setOnboardingCompleted(true);
    Get.offAllNamed<void>(AppRoutes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
