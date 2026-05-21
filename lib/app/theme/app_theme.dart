import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'luna_theme_extension.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.bloom,
      brightness: Brightness.light,
      primary: AppColors.bloom,
      secondary: AppColors.sage,
      tertiary: AppColors.coral,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
    );

    return _base(colorScheme).copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: AppTypography.textTheme(AppColors.ink),
      extensions: const <ThemeExtension<dynamic>>[
        LunaTheme(
          backgroundGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.moonIvory,
              AppColors.sageMist,
              AppColors.lavenderMist,
              AppColors.roseQuartz,
            ],
            stops: <double>[0, 0.36, 0.7, 1],
          ),
          auraGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.roseQuartz,
              AppColors.coralSoft,
              AppColors.waterBlue,
            ],
          ),
          brandMarkBackground: AppColors.moonIvory,
          brandMarkForeground: AppColors.lavenderDeep,
          brandMarkAccent: AppColors.coralWarmth,
          supportText: AppColors.softInk,
          softShadow: AppColors.outline,
        ),
      ],
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.bloom,
      brightness: Brightness.dark,
      primary: AppColors.petal,
      secondary: AppColors.moonstone,
      tertiary: AppColors.coral,
      surface: AppColors.midnight,
      onSurface: AppColors.cream,
    );

    return _base(colorScheme).copyWith(
      scaffoldBackgroundColor: AppColors.midnight,
      textTheme: AppTypography.textTheme(AppColors.cream),
      extensions: const <ThemeExtension<dynamic>>[
        LunaTheme(
          backgroundGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.midnightBlue,
              AppColors.midnightSurface,
              AppColors.deepPlum,
            ],
          ),
          auraGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.midnightSurface,
              AppColors.lavenderDeep,
              AppColors.sageCalm,
            ],
          ),
          brandMarkBackground: AppColors.midnightSurface,
          brandMarkForeground: AppColors.moonlitInk,
          brandMarkAccent: AppColors.coralWarmth,
          supportText: AppColors.moonlitInk,
          softShadow: Color(0x66000000),
        ),
      ],
    );
  }

  static ThemeData _base(ColorScheme colorScheme) {
    return ThemeData(
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          padding: AppSpacing.button,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.small),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ).copyWith(animationDuration: AppMotion.micro),
      ),
    );
  }
}
