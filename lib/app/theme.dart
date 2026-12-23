import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xff091522);
  static const panel = Color(0xff142638);
  static const gold = Color(0xffe6b64e);
  static const emerald = Color(0xff43c6ad);
  static const flame = Color(0xffff8a5c);
  static const sky = Color(0xff6cb4ee);
  static const mistake = Color(0xffd9534f);
  static const lightSquare = Color(0xffead5b1);
  static const darkSquare = Color(0xff926744);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.gold,
    onPrimary: AppColors.background,
    secondary: AppColors.emerald,
    onSecondary: AppColors.background,
    surface: AppColors.background,
    surfaceContainer: AppColors.panel,
    surfaceContainerLow: AppColors.panel,
    secondaryContainer: Color(0xff24405a),
    onSecondaryContainer: AppColors.gold,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
  );
}
