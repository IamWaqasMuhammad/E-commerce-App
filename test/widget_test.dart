import 'dart:convert';

import 'package:e_commerce_app/app/routes/app_pages.dart';
import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/constants/env_config.dart';
import 'package:e_commerce_app/core/localization/app_translations.dart';
import 'package:e_commerce_app/core/models/cart_item_model.dart';
import 'package:e_commerce_app/core/models/categories_response_model.dart';
import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/models/product_model.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/repositories/product_repository.dart';
import 'package:e_commerce_app/core/services/api_service.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/core/utils/theme/app_dark_theme.dart';
import 'package:e_commerce_app/core/utils/theme/app_light_theme.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<ProductModel> _testProducts = <ProductModel>[
  ProductModel(
    id: 1,
    title: 'Double-Breasted Wool Coat',
    subtitle: 'Camel Hair · Coats',
    price: 480,
    rating: 4.9,
    collectionTag: 'COATS',
    genderCategory: 'women',
    productType: 'coat',
    imageUrl: 'assets/images/splash.jpg',
    badge: 'NEW IN',
    description: 'Hand-finished camel hair overcoat with structured lapels.',
    sizes: <String>['S', 'M', 'L'],
    inStock: true,
  ),
  ProductModel(
    id: 2,
    title: 'Pure Cashmere Crewneck',
    subtitle: 'Ivory · Knitwear',
    price: 220,
    rating: 4.8,
    collectionTag: 'KNITWEAR',
    genderCategory: 'women',
    productType: 'shirt',
    imageUrl: 'assets/images/onboarding_1.jpg',
    description: 'Two-ply cashmere knit for effortless layering.',
    sizes: <String>['XS', 'S', 'M', 'L'],
    inStock: true,
  ),
  ProductModel(
    id: 3,
    title: 'Structured Leather Tote',
    subtitle: 'Obsidian · Bags',
    price: 290,
    rating: 4.7,
    collectionTag: 'BAGS',
    genderCategory: 'women',
    productType: 'accessories',
    imageUrl: 'assets/images/onboarding_2.jpg',
    description: 'Vegetable-tanned calfskin tote with brass hardware.',
    sizes: <String>['One Size'],
    inStock: true,
  ),
  ProductModel(
    id: 4,
    title: 'Double-Faced Cashmere Wrap Coat',
    subtitle: 'Espresso · Coats',
    price: 640,
    rating: 5.0,
    collectionTag: 'COATS',
    genderCategory: 'women',
    productType: 'coat',
    imageUrl: 'assets/images/onboarding_3.jpg',
    badge: 'NEW IN',
    description: 'Structured wrap silhouette crafted in double-faced wool.',
    sizes: <String>['S', 'M', 'L'],
    inStock: true,
  ),
];

const List<OrderModel> _testOrders = <OrderModel>[
  OrderModel(
    id: 'ZAY-2025-1042',
    dateLabel: '14 Oct 2025',
    status: 'Delivered',
    total: 510,
    itemCount: 2,
    shippingAddress: '45 Gulberg Main Blvd, Lahore',
  ),
  OrderModel(
    id: 'ZAY-2025-1038',
    dateLabel: '02 Sep 2025',
    status: 'Processing',
    total: 290,
    itemCount: 1,
    shippingAddress: '45 Gulberg Main Blvd, Lahore',
  ),
];

void _seedStoreForUserFlow() {
  final store = AppStoreService.to;
  store.userProfile.value = const UserModel(
    id: 'test-user-1',
    name: 'Amina Khan',
    email: 'amina@zayra.app',
    phone: '+92 300 4123456',
    location: '45 Gulberg Main Blvd, Lahore',
    authProvider: 'email',
  );
  store.wishlistItems.assignAll(<ProductModel>[
    _testProducts[0],
    _testProducts[2],
    _testProducts[3],
  ]);
  store.cartItems.assignAll(<CartItemModel>[
    CartItemModel(
      product: _testProducts[1],
      selectedSize: 'M',
      selectedColor: 'Ivory',
      quantity: 1,
    ),
    CartItemModel(
      product: _testProducts[2],
      selectedSize: 'One Size',
      selectedColor: 'Obsidian',
      quantity: 1,
    ),
  ]);
  store.orders.assignAll(_testOrders);
}

class _FakeProductRepository implements ProductRepository {
  @override
  Future<HealthStatusModel> checkHealth() async {
    return const HealthStatusModel(
      success: true,
      status: 'healthy',
      service: 'FitNSTYLE API',
      version: '1.0.0',
      environment: 'test',
      timestamp: '2026-10-17T12:10:51.644Z',
    );
  }

  @override
  Future<ProductsResponseModel> getProducts({
    String? gender,
    String? type,
    String? search,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    var items = _testProducts.toList();
    if (gender != null && gender.trim().isNotEmpty) {
      final g = gender.trim().toLowerCase();
      items = items
          .where((item) => item.genderCategory.toLowerCase() == g)
          .toList();
    }
    if (type != null && type.trim().isNotEmpty) {
      final t = type.trim().toLowerCase();
      items = items
          .where((item) => item.productType.toLowerCase() == t)
          .toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final tokens = search
          .trim()
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .where((token) => token.isNotEmpty)
          .toList();
      items = items.where((product) {
        final haystack =
            '${product.title} ${product.description} ${product.subtitle} ${product.productType} ${product.genderCategory}'
                .toLowerCase();
        return tokens.every(haystack.contains);
      }).toList();
    }

    return ProductsResponseModel(
      success: true,
      count: items.length,
      appliedFilters: <String, String>{
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        if (type != null && type.isNotEmpty) 'type': type,
        if (search != null && search.isNotEmpty) 'search': search,
      },
      data: items,
    );
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    return _testProducts.firstWhere(
      (item) => item.id == id,
      orElse: () => _testProducts.first,
    );
  }

  @override
  Future<CategoriesResponseModel> getCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const CategoriesResponseModel(
      genderCategories: <String>['men', 'women', 'kids'],
      productTypes: <String>[
        'shirt',
        'dress',
        'pant',
        'footwear',
        'accessories',
      ],
      sizes: <String>['XS', 'S', 'M', 'L', 'XL'],
      priceRange: PriceRangeModel(min: 220, max: 640),
      totalProducts: 4,
    );
  }
}

class _FakeAuthRepository implements AuthRepository {
  bool loggedIn = false;
  bool requireConfirmation = false;

  @override
  bool hasActiveSession() => loggedIn;

  @override
  void syncActiveUserToStore() {
    if (loggedIn) {
      AppStoreService.to.userProfile.value = AppStoreService
          .to
          .userProfile
          .value
          .copyWith(name: 'Amina Khan', email: 'amina@zayra.app');
    }
  }

  @override
  Future<AuthActionResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    loggedIn = true;
    AppStoreService.to.userProfile.value = AppStoreService.to.userProfile.value
        .copyWith(email: email.trim());
    return AuthActionResult(
      success: true,
      message: 'Signed in to Zayra (${email.trim()}).',
    );
  }

  @override
  Future<AuthActionResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (requireConfirmation) {
      return AuthActionResult(
        success: true,
        requiresEmailConfirmation: true,
        message: 'Check $email to confirm your account.',
      );
    }
    loggedIn = true;
    AppStoreService.to.userProfile.value = AppStoreService.to.userProfile.value
        .copyWith(name: fullName.trim(), email: email.trim());
    return AuthActionResult(
      success: true,
      message: 'Welcome to Zayra, ${fullName.trim()}.',
    );
  }

  @override
  Future<AuthActionResult> signInWithGoogle() async {
    loggedIn = true;
    return const AuthActionResult(
      success: true,
      message: 'Signed in with Google.',
    );
  }

  @override
  Future<AuthActionResult> sendPasswordResetEmail({
    required String email,
  }) async {
    return AuthActionResult(
      success: true,
      message: 'Recovery instructions sent to ${email.trim()}.',
    );
  }

  @override
  Future<void> signOut() async {
    loggedIn = false;
  }
}

Widget _buildTestApp({
  required String initialRoute,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return GetMaterialApp(
    translations: AppTranslations(),
    locale: AppTranslations.englishLocale,
    fallbackLocale: AppTranslations.englishLocale,
    theme: AppLightTheme.theme,
    darkTheme: AppDarkTheme.theme,
    themeMode: themeMode,
    initialRoute: initialRoute,
    getPages: AppPages.pages,
  );
}

void main() {
  late _FakeAuthRepository fakeAuth;

  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put<AppStoreService>(AppStoreService(), permanent: true);
    Get.put<StorageService>(
      StorageService(useMemoryOnly: true),
      permanent: true,
    );
    Get.put<ProductRepository>(_FakeProductRepository(), permanent: true);
    fakeAuth = _FakeAuthRepository();
    Get.put<AuthRepository>(fakeAuth, permanent: true);
  });

  tearDown(Get.reset);

  testWidgets('Splash transitions to Onboarding automatically', (tester) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.splash));

    expect(find.text('ZAYRA'), findsOneWidget);
    expect(find.text('INITIALIZING'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 950));
    expect(find.text('LOADING STORE'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1350));
    await tester.pumpAndSettle();

    expect(find.text('Refined Style in Every Thread'), findsOneWidget);
  });

  testWidgets('Onboarding switches slides and navigates to Login', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        initialRoute: AppRoutes.onboarding,
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Refined Style in Every Thread'), findsOneWidget);
    expect(find.text('CONTINUE'), findsOneWidget);

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.text('Modern Tailoring for Every Season'), findsOneWidget);

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.text('Your Wardrobe, Delivered to You'), findsOneWidget);
    expect(find.text('EXPLORE COLLECTION'), findsOneWidget);

    await tester.tap(find.text('EXPLORE COLLECTION'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('Login navigates to Forgot Password and Sign Up', (tester) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.login));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Facebook'), findsNothing);

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'amina@zayra.app');
    await tester.tap(find.text('SEND RESET LINK'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Check Your Inbox'), findsOneWidget);
    expect(find.text('BACK TO SIGN IN'), findsOneWidget);

    await tester.tap(find.text('BACK TO SIGN IN'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('Register updates password strength and match feedback', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.register));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsNWidgets(2));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), 'Zayra2026!');
    await tester.enterText(fields.at(3), 'Zayra2026!');
    await tester.pump();

    expect(find.text('Security rating: Strong'), findsOneWidget);
    expect(find.text('Passwords seamlessly match'), findsOneWidget);
  });

  testWidgets('Home loads products, toggles theme, and navigates via Navbar', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.home));
    expect(find.text('LOADING PRODUCTS...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('NEW COLLECTION'), findsOneWidget);
    expect(find.text('New Arrivals'), findsOneWidget);
    expect(find.text('Double-Breasted Wool Coat'), findsAtLeastNWidgets(1));

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    expect(AppStoreService.to.themeMode.value, ThemeMode.dark);
    expect(await StorageService.to.getThemeMode(), ThemeMode.dark);

    await tester.tap(find.text('COATS'));
    await tester.pumpAndSettle();
    expect(
      find.text('Double-Faced Cashmere Wrap Coat'),
      findsAtLeastNWidgets(1),
    );

    await tester.tap(find.text('CATEGORY'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Collections & Categories'), findsOneWidget);
  });

  testWidgets('Categories filters departments and handles empty filter state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        initialRoute: AppRoutes.categories,
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Collections & Categories'), findsOneWidget);
    expect(find.text('6 Disciplines'), findsOneWidget);

    await tester.tap(find.text('LEATHERGOODS'));
    await tester.pumpAndSettle();
    expect(find.text('3 Disciplines'), findsOneWidget);
    expect(find.text('Bags & Leather'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzznomatch');
    await tester.pumpAndSettle();
    expect(find.text('No Matching Department'), findsOneWidget);

    await tester.ensureVisible(find.text('RESET FILTERS'));
    await tester.tap(find.text('RESET FILTERS'));
    await tester.pumpAndSettle();
    expect(find.text('6 Disciplines'), findsOneWidget);
  });

  testWidgets('Search filters live results and handles empty state', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.search));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('INSTANT PREVIEW'), findsOneWidget);
    expect(find.text('Pure Cashmere Crewneck'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'unknownpiecexyz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('No Matching Products'), findsOneWidget);

    await tester.tap(find.text('CLEAR SEARCH'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Double-Breasted Wool Coat'), findsOneWidget);
  });

  testWidgets(
    'Wishlist displays saved items, filters, moves to bag, and clears',
    (tester) async {
      _seedStoreForUserFlow();
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.wishlist));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Wishlist'), findsOneWidget);
      expect(find.text('3 Saved'), findsOneWidget);
      expect(find.text('Double-Breasted Wool Coat'), findsOneWidget);

      await tester.tap(find.text('BAGS').first);
      await tester.pumpAndSettle();
      expect(find.text('Structured Leather Tote'), findsOneWidget);
      expect(find.text('Double-Breasted Wool Coat'), findsNothing);

      await tester.tap(find.text('ALL'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('MOVE TO BAG').first);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('2 Saved'), findsOneWidget);

      await tester.tap(find.text('CLEAR ALL'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Your Wishlist Is Empty'), findsOneWidget);
    },
  );

  testWidgets(
    'Cart adjusts quantities, applies promo code, and clears to empty state',
    (tester) async {
      _seedStoreForUserFlow();
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.cart));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Your Bag'), findsOneWidget);
      expect(find.text('2 Items'), findsOneWidget);
      expect(find.text('\$510'), findsAtLeastNWidgets(1));

      await tester.tap(find.byTooltip('Increase quantity').first);
      await tester.pumpAndSettle();
      expect(find.text('3 Items'), findsOneWidget);
      expect(find.text('\$730'), findsAtLeastNWidgets(1));

      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'ZAYRA10');
      await tester.tap(find.text('APPLY'));
      await tester.pumpAndSettle();
      expect(find.text('-\$73'), findsOneWidget);
      expect(find.text('\$657'), findsOneWidget);

      final store = AppStoreService.to;
      store.clearCart();
      await tester.pumpAndSettle();
      expect(find.text('0 Items'), findsOneWidget);
    },
  );

  testWidgets(
    'Profile displays user details, orders, and navigates to Settings',
    (tester) async {
      _seedStoreForUserFlow();
      await tester.pumpWidget(
        _buildTestApp(
          initialRoute: AppRoutes.profile,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Amina Khan'), findsOneWidget);
      expect(find.text('ZAY-2025-1042'), findsOneWidget);

      await tester.ensureVisible(find.text('App Settings'));
      await tester.tap(find.text('App Settings'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Theme Mode'), findsOneWidget);
    },
  );

  testWidgets(
    'Settings updates theme mode locally, toggles notifications, and resets defaults',
    (tester) async {
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.settings));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(AppStoreService.to.themeMode.value, ThemeMode.dark);
      expect(await StorageService.to.getThemeMode(), ThemeMode.dark);

      await tester.ensureVisible(find.text('Style Updates'));
      await tester.tap(find.text('Style Updates'));
      await tester.pumpAndSettle();
      expect(AppStoreService.to.editorialNewsletter.value, isTrue);

      await tester.ensureVisible(find.text('Reset All Preferences'));
      await tester.tap(find.text('Reset All Preferences'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(AppStoreService.to.themeMode.value, ThemeMode.system);
      expect(await StorageService.to.getThemeMode(), ThemeMode.system);
      expect(AppStoreService.to.editorialNewsletter.value, isFalse);
    },
  );

  testWidgets('Wishlist renders without overflow on narrow 320px viewport', (
    tester,
  ) async {
    _seedStoreForUserFlow();
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.wishlist));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Double-Faced Cashmere Wrap Coat'), findsOneWidget);
    expect(find.text('MOVE TO BAG'), findsAtLeastNWidgets(1));
  });

  testWidgets(
    'Product Details opens from Home, selects variants, and adds to bag',
    (tester) async {
      _seedStoreForUserFlow();
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.home));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Double-Breasted Wool Coat').first);
      await tester.tap(find.text('Double-Breasted Wool Coat').first);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('PRODUCT DETAILS'), findsOneWidget);
      expect(find.text('SELECT SIZE'), findsOneWidget);

      await tester.ensureVisible(find.text('L'));
      await tester.tap(find.text('L'));
      await tester.tap(find.byTooltip('Increase quantity'));
      await tester.pumpAndSettle();

      expect(find.text('BUY NOW · \$960'), findsOneWidget);

      await tester.tap(find.text('ADD TO BAG'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(AppStoreService.to.cartTotalQuantity, 4);
    },
  );

  testWidgets(
    'Checkout opens from Cart, validates shipping, and confirms COD order',
    (tester) async {
      _seedStoreForUserFlow();
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.cart));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('PROCEED TO CHECKOUT'));
      await tester.tap(find.text('PROCEED TO CHECKOUT'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('1 · SHIPPING DETAILS'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(4), '54000');
      await tester.ensureVisible(find.text('Express Priority Courier (+\$18)'));
      await tester.tap(find.text('Express Priority Courier (+\$18)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('PLACE ORDER · \$528'));
      await tester.tap(find.text('PLACE ORDER · \$528'));
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('ORDER CONFIRMED'), findsOneWidget);
      expect(find.text('ZAY-${DateTime.now().year}-1003'), findsOneWidget);
      expect(AppStoreService.to.cartTotalQuantity, 0);
    },
  );

  testWidgets('Cart renders without overflow on narrow 320px viewport', (
    tester,
  ) async {
    _seedStoreForUserFlow();
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.cart));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Your Bag'), findsOneWidget);
    expect(find.text('PROCEED TO CHECKOUT'), findsOneWidget);
  });

  testWidgets(
    'Profile opens separate Order History screen and filters orders',
    (tester) async {
      _seedStoreForUserFlow();
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.profile));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Order History'));
      await tester.tap(find.text('Order History'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Order History'), findsOneWidget);
      expect(find.text('ZAY-2025-1042'), findsOneWidget);
      expect(find.text('ZAY-2025-1038'), findsOneWidget);

      await tester.tap(find.text('DELIVERED').first);
      await tester.pumpAndSettle();
      expect(find.text('ZAY-2025-1042'), findsOneWidget);
      expect(find.text('ZAY-2025-1038'), findsNothing);
    },
  );

  testWidgets('Settings switches app language live via GetX Translations', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.settings));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Language'));
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(AppStoreService.to.selectedLanguage.value, 'Français');
    expect(Get.locale, AppTranslations.frenchLocale);
    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('APPARENCE'), findsOneWidget);

    await tester.ensureVisible(find.text('Langue'));
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Urdu'));
    await tester.pumpAndSettle();

    expect(AppStoreService.to.selectedLanguage.value, 'Urdu');
    expect(Get.locale, AppTranslations.urduLocale);
    expect(find.text('سیٹنگز'), findsOneWidget);
  });

  testWidgets(
    'Splash skips Onboarding and routes to Login when onboarding completed',
    (tester) async {
      await StorageService.to.setOnboardingCompleted(true);

      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.splash));
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.login);
      expect(find.text('Welcome Back'), findsOneWidget);
    },
  );

  testWidgets(
    'Splash routes directly to Home when user has an active session',
    (tester) async {
      fakeAuth.loggedIn = true;

      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.splash));
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.home);
      expect(find.text('NEW COLLECTION'), findsOneWidget);
    },
  );

  testWidgets('Login signs in via Email and Google without Facebook button', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.login));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Facebook'), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'amina@zayra.app');
    await tester.enterText(fields.at(1), 'secret123');

    await tester.ensureVisible(find.text('SIGN IN'));
    await tester.tap(find.text('SIGN IN'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.home);
    expect(fakeAuth.loggedIn, isTrue);
  });

  testWidgets(
    'Register signs up via Email without Facebook and routes on confirmation',
    (tester) async {
      fakeAuth.requireConfirmation = true;

      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.register));
      await tester.pumpAndSettle();

      expect(find.text('Sign up with Facebook'), findsNothing);
      expect(find.text('Sign up with Google'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Amina Khan');
      await tester.enterText(fields.at(1), 'amina@zayra.app');
      await tester.enterText(fields.at(2), 'Zayra2026!');
      await tester.enterText(fields.at(3), 'Zayra2026!');

      await tester.ensureVisible(find.text('Create Account').last);
      await tester.tap(find.text('Create Account').last);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.login);
    },
  );

  test(
    'StorageService & AppStoreService persist and restore theme mode locally',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final persistentStorage = StorageService();
      Get.replace<StorageService>(persistentStorage);

      AppStoreService.to.setThemeMode(ThemeMode.dark);
      await testerPumpEventQueue();
      expect(await persistentStorage.getThemeMode(), ThemeMode.dark);

      final restoredStore = AppStoreService();
      await restoredStore.loadSavedPreferences(persistentStorage);
      expect(restoredStore.themeMode.value, ThemeMode.dark);
    },
  );

  test(
    'ApiProductRepository implements /health, /products, /products/:id, and /categories per API docs',
    () async {
      final requestedUris = <Uri>[];
      final mockClient = MockClient((request) async {
        requestedUris.add(request.url);
        if (request.url.path == '/api/v1/health') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'status': 'healthy',
              'service': 'FitNSTYLE API',
              'version': '1.0.0',
              'environment': 'development',
              'timestamp': '2026-10-17T12:10:51.644Z',
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/products') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'count': 1,
              'appliedFilters': <String, dynamic>{
                'gender': 'women',
                'type': 'dress',
              },
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 2,
                  'title': 'Blossom Wrap Midi Dress',
                  'description': 'Silk wrap dress',
                  'price': 3499,
                  'rating': 4.8,
                  'genderCategory': 'women',
                  'productType': 'dress',
                  'sizes': <String>['XS', 'S', 'M', 'L'],
                  'inStock': true,
                  'imageUrl': 'https://example.com/dress.jpg',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/products/2') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'id': 2,
                'title': 'Blossom Wrap Midi Dress',
                'description': 'Silk wrap dress',
                'price': 3499,
                'rating': 4.8,
                'genderCategory': 'women',
                'productType': 'dress',
                'sizes': <String>['XS', 'S', 'M', 'L'],
                'inStock': true,
                'imageUrl': 'https://example.com/dress.jpg',
              },
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/categories') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'genderCategories': <String>['men', 'women', 'kids'],
                'productTypes': <String>[
                  'shirt',
                  'dress',
                  'pant',
                  'footwear',
                  'accessories',
                ],
                'sizes': <String>['XS', 'S', 'M', 'L', 'XL'],
                'priceRange': <String, dynamic>{'min': 899, 'max': 6999},
                'totalProducts': 10,
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode(<String, dynamic>{
            'success': false,
            'message': 'Resource not found',
          }),
          404,
        );
      });

      final apiService = ApiService(
        client: mockClient,
        baseUrl: 'https://fit-nstyle.koyeb.app/api/v1',
      );
      final repo = ApiProductRepository(apiService);

      final health = await repo.checkHealth();
      expect(health.success, isTrue);
      expect(health.service, 'FitNSTYLE API');

      final products = await repo.getProducts(
        gender: 'women',
        type: 'dress',
        search: 'midi',
      );
      expect(products.count, 1);
      expect(products.data.first.title, 'Blossom Wrap Midi Dress');
      expect(products.data.first.subtitle, 'Women · Dress');
      expect(requestedUris.last.queryParameters['gender'], 'women');
      expect(requestedUris.last.queryParameters['type'], 'dress');
      expect(requestedUris.last.queryParameters['search'], 'midi');

      final detail = await repo.getProductById(2);
      expect(detail.id, 2);
      expect(detail.price, 3499);

      final categories = await repo.getCategories();
      expect(categories.totalProducts, 10);
      expect(categories.priceRange.min, 899);
      expect(categories.priceRange.max, 6999);
      expect(
        categories.genderCategories,
        containsAll(<String>['men', 'women', 'kids']),
      );

      expect(
        () => apiService.getJson('/unknown'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having((e) => e.message, 'message', 'Resource not found'),
        ),
      );
    },
  );

  test('EnvConfig uses FitNSTYLE base URL and reads loaded .env keys', () {
    expect(EnvConfig.apiBaseUrl, 'https://fit-nstyle.koyeb.app/api/v1');

    dotenv.loadFromString(
      envString:
          'API_BASE_URL=https://fit-nstyle.koyeb.app/api/v1\nAPI_TIMEOUT_SECONDS=25\nSUPABASE_URL=https://custom.supabase.co\n',
    );

    expect(EnvConfig.apiBaseUrl, 'https://fit-nstyle.koyeb.app/api/v1');
    expect(EnvConfig.apiTimeoutSeconds, 25);
    expect(EnvConfig.supabaseUrl, 'https://custom.supabase.co');
  });
}

Future<void> testerPumpEventQueue() =>
    Future<void>.delayed(const Duration(milliseconds: 20));
