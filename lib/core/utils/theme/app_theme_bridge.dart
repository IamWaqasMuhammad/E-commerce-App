// GetX still uses the Flutter Material types at its app boundary.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'app_dark_theme.dart';
import 'app_light_theme.dart';

abstract final class AppThemeBridge {
  static final getxLight = flutter_material.ThemeData.light();
  static final getxDark = flutter_material.ThemeData.dark();

  static void changeMode(ThemeMode mode) {
    Get.changeThemeMode(switch (mode) {
      ThemeMode.system => flutter_material.ThemeMode.system,
      ThemeMode.light => flutter_material.ThemeMode.light,
      ThemeMode.dark => flutter_material.ThemeMode.dark,
    });
  }

  static Widget build(BuildContext context, Widget? child) {
    final brightness = flutter_material.Theme.of(context).brightness;
    return Theme(
      data: brightness == Brightness.dark
          ? AppDarkTheme.theme
          : AppLightTheme.theme,
      child: ScaffoldMessenger(child: child ?? const SizedBox.shrink()),
    );
  }
}
