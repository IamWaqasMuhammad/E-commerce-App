import 'package:e_commerce_app/features/auth/binding/auth_binding.dart';
import 'package:e_commerce_app/features/auth/views/forgot_password/view/forgot_password_view.dart';
import 'package:e_commerce_app/features/auth/views/login/view/login_view.dart';
import 'package:e_commerce_app/features/auth/views/register/view/register_view.dart';
import 'package:e_commerce_app/features/cart/binding/cart_binding.dart';
import 'package:e_commerce_app/features/cart/view/cart_view.dart';
import 'package:e_commerce_app/features/categories/binding/categories_binding.dart';
import 'package:e_commerce_app/features/categories/view/categories_view.dart';
import 'package:e_commerce_app/features/checkout/binding/checkout_binding.dart';
import 'package:e_commerce_app/features/checkout/view/checkout_view.dart';
import 'package:e_commerce_app/features/home/binding/home_binding.dart';
import 'package:e_commerce_app/features/home/views/home_view.dart';
import 'package:e_commerce_app/features/onboarding/binding/onboarding_binding.dart';
import 'package:e_commerce_app/features/onboarding/view/onboarding_view.dart';
import 'package:e_commerce_app/features/product_details/binding/product_details_binding.dart';
import 'package:e_commerce_app/features/product_details/view/product_details_view.dart';
import 'package:e_commerce_app/features/profile/binding/order_history_binding.dart';
import 'package:e_commerce_app/features/profile/binding/profile_binding.dart';
import 'package:e_commerce_app/features/profile/view/order_history_view.dart';
import 'package:e_commerce_app/features/profile/view/profile_view.dart';
import 'package:e_commerce_app/features/search/binding/search_binding.dart';
import 'package:e_commerce_app/features/search/view/search_view.dart';
import 'package:e_commerce_app/features/settings/binding/settings_binding.dart';
import 'package:e_commerce_app/features/settings/view/settings_view.dart';
import 'package:e_commerce_app/features/splash/binding/splash_binding.dart';
import 'package:e_commerce_app/features/splash/view/splash_view.dart';
import 'package:e_commerce_app/features/wishlists/binding/wishlist_binding.dart';
import 'package:e_commerce_app/features/wishlists/view/wishlist_view.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<void>>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesView(),
      binding: CategoriesBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetails,
      page: () => const ProductDetailsView(),
      binding: ProductDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchView(),
      binding: SearchBinding(),
    ),
    GetPage(
      name: AppRoutes.wishlist,
      page: () => const WishlistView(),
      binding: WishlistBinding(),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: CartBinding(),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.orderHistory,
      page: () => const OrderHistoryView(),
      binding: OrderHistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
  ];
}
