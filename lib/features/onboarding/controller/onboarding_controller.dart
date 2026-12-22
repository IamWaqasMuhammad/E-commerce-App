import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';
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

  static const List<String> featureHighlights = <String>[
    'TAILORED FIT',
    'NATURAL LINEN',
    'FAST DELIVERY',
  ];

  static const List<OnboardingSlideData> slides = <OnboardingSlideData>[
    OnboardingSlideData(
      imagePath: 'assets/images/onboarding_1.jpg',
      editionLabel: '01 / 03',
      pillLabel: 'NEW COLLECTION',
      title: 'Refined Style in Every Thread',
      subtitle:
          'Discover everyday wardrobe essentials and modern seasonal silhouettes crafted for lasting comfort.',
    ),
    OnboardingSlideData(
      imagePath: 'assets/images/onboarding_2.jpg',
      editionLabel: '02 / 03',
      pillLabel: 'EFFORTLESS FIT',
      title: 'Modern Tailoring for Every Season',
      subtitle:
          'Versatile tops, tailored trousers, and everyday accessories designed to pair effortlessly from day to evening.',
    ),
    OnboardingSlideData(
      imagePath: 'assets/images/onboarding_3.jpg',
      editionLabel: '03 / 03',
      pillLabel: 'SEAMLESS SHOPPING',
      title: 'Your Wardrobe, Delivered to You',
      subtitle:
          'Enjoy easy size selection, wishlist saving, and reliable doorstep delivery with Cash on Delivery.',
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
