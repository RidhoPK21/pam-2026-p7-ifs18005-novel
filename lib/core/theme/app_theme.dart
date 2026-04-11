// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    textTheme: AppTypography.textTheme,
    colorScheme: const ColorScheme.light(
      primary: kNovelLightPrimary,
      onPrimary: kNovelLightOnPrimary,
      primaryContainer: kNovelLightPrimaryContainer,
      onPrimaryContainer: kNovelLightOnPrimaryContainer,
      secondary: kNovelLightSecondary,
      onSecondary: kNovelLightOnSecondary,
      secondaryContainer: kNovelLightSecondaryContainer,
      onSecondaryContainer: kNovelLightOnSecondaryContainer,
      tertiary: kNovelLightTertiary,
      onTertiary: kNovelLightOnTertiary,
      error: kNovelLightError,
      onError: kNovelLightOnError,
      errorContainer: kNovelLightErrorContainer,
      onErrorContainer: kNovelLightOnErrorContainer,
      surface: kNovelLightSurface,
      onSurface: kNovelLightOnSurface,
      surfaceContainerHighest: kNovelLightSurfaceVariant,
      onSurfaceVariant: kNovelLightOnSurfaceVariant,
      outline: kNovelLightOutline,
    ),
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    textTheme: AppTypography.textTheme,
    colorScheme: const ColorScheme.dark(
      primary: kNovelDarkPrimary,
      onPrimary: kNovelDarkOnPrimary,
      primaryContainer: kNovelDarkPrimaryContainer,
      onPrimaryContainer: kNovelDarkOnPrimaryContainer,
      secondary: kNovelDarkSecondary,
      onSecondary: kNovelDarkOnSecondary,
      secondaryContainer: kNovelDarkSecondaryContainer,
      onSecondaryContainer: kNovelDarkOnSecondaryContainer,
      tertiary: kNovelDarkTertiary,
      onTertiary: kNovelDarkOnTertiary,
      error: kNovelDarkError,
      onError: kNovelDarkOnError,
      errorContainer: kNovelDarkErrorContainer,
      onErrorContainer: kNovelDarkOnErrorContainer,
      surface: kNovelDarkSurface,
      onSurface: kNovelDarkOnSurface,
      surfaceContainerHighest: kNovelDarkSurfaceVariant,
      onSurfaceVariant: kNovelDarkOnSurfaceVariant,
      outline: kNovelDarkOutline,
    ),
  );
}