import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const ground = Color(0xFFEDF0F3);
  static const ink = Color(0xFF12161C);
  static const body = Color(0xFF3B4552);
  static const muted = Color(0xFF55606E);
  static const line = Color(0xFFCBD2DA);
  static const field = Color(0xFF8792A0);
  static const blue = Color(0xFF1D4ED8);
  static const selected = Color(0xFFE3ECFF);
  static const person = Color(0xFF743200);
  static const waiting = Color(0xFFFFEFD9);
  static const onDarkMuted = Color(0xFFD5DBE3);
}

abstract final class AppText {
  static const title = TextStyle(
    fontSize: 30,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.9,
  );
  static const section = TextStyle(
    fontSize: 20,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );
  static const heading = TextStyle(
    fontSize: 17,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(fontSize: 16, height: 1.55);
  static const lead = TextStyle(fontSize: 18, height: 1.6);
  static const strong = TextStyle(
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w600,
  );
  static const small = TextStyle(
    fontSize: 14,
    height: 1.5,
    color: AppColors.muted,
  );
  static const label = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.muted,
  );
}

ThemeData buildTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  const label = TextStyle(
    fontFamily: 'IBMPlexSansKR',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  const padding = EdgeInsets.symmetric(horizontal: 18, vertical: 12);
  return ThemeData(
    fontFamily: 'IBMPlexSansKR',
    scaffoldBackgroundColor: AppColors.ground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      onSurface: AppColors.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: padding,
        shape: shape,
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: padding,
        shape: shape,
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.field),
        textStyle: label.copyWith(fontWeight: FontWeight.w400),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.field),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.blue, width: 2),
      ),
    ),
  );
}
