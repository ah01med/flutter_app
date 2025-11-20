// Unified theme for BelajarHub (affordability, trust, coordination)

import 'package:flutter/material.dart';

import 'package:belajarhub/utils/constants.dart';

const Color gradientStart = colorMainSkyBlue;
const Color gradientMiddle = Color(0xFF1E8CFF);
const Color gradientEnd = colorLightBlue;
const Color primaryGold = colorGold;
const Color textLight = Colors.white;
const Color inputDark = colorLightGray;

ThemeData getAppTheme() {
  const Color tutorPrimary = colorMainSkyBlue;
  const Color tutorText = colorDarkGray;
  const Color tutorSuccess = colorLightGreen;
  const Color tutorError = colorLightRed;
  const Color tutorSurface = Colors.white;

  final base = ThemeData.light(useMaterial3: true);
  final colorScheme = base.colorScheme.copyWith(
    primary: tutorPrimary,
    onPrimary: Colors.white,
    secondary: tutorSuccess,
    onSecondary: Colors.white,
    tertiary: tutorSuccess,
    onTertiary: Colors.white,
    error: tutorError,
    onError: Colors.white,
    background: tutorPrimary,
    onBackground: Colors.white,
    surface: tutorSurface,
    onSurface: tutorText,
    primaryContainer: tutorPrimary,
    onPrimaryContainer: Colors.white,
    secondaryContainer: tutorSuccess.withOpacity(0.18),
    onSecondaryContainer: tutorSuccess,
    surfaceTint: Colors.transparent,
    outline: tutorPrimary.withOpacity(0.45),
    outlineVariant: tutorPrimary.withOpacity(0.18),
    inverseSurface: tutorText,
    onInverseSurface: Colors.white,
    scrim: Colors.black38,
    inversePrimary: tutorPrimary.withOpacity(0.85),
  );

  final textTheme = base.textTheme.apply(
    bodyColor: tutorText,
    displayColor: tutorText,
    decorationColor: tutorText,
  );

  return base.copyWith(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.background,
    textTheme: textTheme,
    primaryTextTheme: textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.primary,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: tutorSurface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tutorSurface,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      labelStyle: const TextStyle(color: tutorText),
      hintStyle: TextStyle(color: tutorText.withOpacity(0.55)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: tutorPrimary, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: tutorError, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: tutorError, width: 1.4),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: tutorPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tutorSuccess,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: tutorPrimary,
        side: const BorderSide(color: tutorPrimary, width: 1.2),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: tutorSuccess,
      foregroundColor: Colors.white,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: tutorSurface,
      selectedColor: tutorSuccess.withOpacity(0.18),
      secondarySelectedColor: tutorSuccess,
      labelStyle: const TextStyle(color: tutorText),
      secondaryLabelStyle: const TextStyle(color: tutorText),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white.withOpacity(0.7),
      indicatorColor: Colors.white,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
    ),
    listTileTheme: const ListTileThemeData(textColor: tutorText, iconColor: tutorText),
    dividerColor: Colors.white30,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tutorError,
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      actionTextColor: Colors.white,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tutorSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) return tutorPrimary;
        return tutorSurface;
      }),
      checkColor: MaterialStateProperty.all<Color>(Colors.white),
      side: BorderSide(color: colorScheme.outlineVariant, width: 1.2),
    ),
    radioTheme: RadioThemeData(
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) return tutorPrimary;
        return colorScheme.outlineVariant;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) return Colors.white;
        return tutorSurface;
      }),
      trackColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) return tutorPrimary.withOpacity(0.65);
        return colorScheme.outlineVariant;
      }),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Colors.white),
  );
}
