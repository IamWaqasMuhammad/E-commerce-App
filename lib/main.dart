import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/localization/app_translations.dart';
import 'core/utils/theme/app_theme_bridge.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'ZAYRA',
    debugShowCheckedModeBanner: false,
    translations: AppTranslations(),
    locale: AppTranslations.englishLocale,
    fallbackLocale: AppTranslations.englishLocale,
    theme: AppThemeBridge.getxLight,
    darkTheme: AppThemeBridge.getxDark,
    localizationsDelegates: const [DefaultMaterialLocalizations.delegate],
    builder: AppThemeBridge.build,
    initialRoute: AppRoutes.splash,
    getPages: AppPages.pages,
  );
}
