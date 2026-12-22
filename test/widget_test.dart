import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/features/splash/service/splash_startup_service.dart';
import 'package:e_commerce_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class _SignedOutStartup implements SplashStartup {
  @override
  Future<bool> prepare() async => false;
}

void main() {
  testWidgets('Splash restores the saved theme and keeps theme changes live', (
    tester,
  ) async {
    Get.testMode = true;
    addTearDown(() {
      Get.reset();
      Get.testMode = false;
    });
    final storage = Get.put(StorageService(useMemoryOnly: true));
    Get.put<SplashStartup>(_SignedOutStartup());
    await storage.setOnboardingCompleted(true);
    await storage.setThemeMode(ThemeMode.dark);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.login);
    final login = find.text('Welcome Back');
    expect(login, findsOneWidget);
    expect(Theme.of(tester.element(login)).brightness, Brightness.dark);
    expect(Get.isDarkMode, isTrue);

    AppStoreService.to.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(login)).brightness, Brightness.light);
    expect(Get.isDarkMode, isFalse);
    expect(await storage.getThemeMode(), ThemeMode.light);
  });
}
