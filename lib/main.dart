import 'package:e_commerce_app/core/constants/env_config.dart';
import 'package:e_commerce_app/core/localization/app_translations.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/core/utils/theme/app_dark_theme.dart';
import 'package:e_commerce_app/core/utils/theme/app_light_theme.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    publishableKey: EnvConfig.supabasePublishableKey,
  );

  final store = AppStoreService.to;
  final storage = StorageService.to;
  await store.loadSavedPreferences(storage);
  final authRepo = Get.put<AuthRepository>(
    SupabaseAuthRepository(store),
    permanent: true,
  );

  Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
    if (data.event == AuthChangeEvent.signedIn && data.session != null) {
      authRepo.syncActiveUserToStore();
      await storage.setOnboardingCompleted(true);
      if (Get.currentRoute == AppRoutes.login ||
          Get.currentRoute == AppRoutes.register ||
          Get.currentRoute == AppRoutes.onboarding) {
        Get.offAllNamed<void>(AppRoutes.home);
      }
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Zayra',
    debugShowCheckedModeBanner: false,
    translations: AppTranslations(),
    locale: AppTranslations.localeForLanguage(
      AppStoreService.to.selectedLanguage.value,
    ),
    fallbackLocale: AppTranslations.englishLocale,
    theme: AppLightTheme.theme,
    darkTheme: AppDarkTheme.theme,
    themeMode: AppStoreService.to.themeMode.value,
    initialRoute: AppRoutes.splash,
    getPages: AppPages.pages,
  );
}
