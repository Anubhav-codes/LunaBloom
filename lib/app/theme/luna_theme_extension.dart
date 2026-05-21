import 'package:flutter/material.dart';

@immutable
class LunaTheme extends ThemeExtension<LunaTheme> {
  const LunaTheme({
    required this.backgroundGradient,
    required this.auraGradient,
    required this.brandMarkBackground,
    required this.brandMarkForeground,
    required this.brandMarkAccent,
    required this.supportText,
    required this.softShadow,
  });

  final LinearGradient backgroundGradient;
  final LinearGradient auraGradient;
  final Color brandMarkBackground;
  final Color brandMarkForeground;
  final Color brandMarkAccent;
  final Color supportText;
  final Color softShadow;

  @override
  LunaTheme copyWith({
    LinearGradient? backgroundGradient,
    LinearGradient? auraGradient,
    Color? brandMarkBackground,
    Color? brandMarkForeground,
    Color? brandMarkAccent,
    Color? supportText,
    Color? softShadow,
  }) {
    return LunaTheme(
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      auraGradient: auraGradient ?? this.auraGradient,
      brandMarkBackground: brandMarkBackground ?? this.brandMarkBackground,
      brandMarkForeground: brandMarkForeground ?? this.brandMarkForeground,
      brandMarkAccent: brandMarkAccent ?? this.brandMarkAccent,
      supportText: supportText ?? this.supportText,
      softShadow: softShadow ?? this.softShadow,
    );
  }

  @override
  LunaTheme lerp(ThemeExtension<LunaTheme>? other, double t) {
    if (other is! LunaTheme) {
      return this;
    }

    return LunaTheme(
      backgroundGradient:
          LinearGradient.lerp(
            backgroundGradient,
            other.backgroundGradient,
            t,
          ) ??
          backgroundGradient,
      auraGradient:
          LinearGradient.lerp(auraGradient, other.auraGradient, t) ??
          auraGradient,
      brandMarkBackground:
          Color.lerp(brandMarkBackground, other.brandMarkBackground, t) ??
          brandMarkBackground,
      brandMarkForeground:
          Color.lerp(brandMarkForeground, other.brandMarkForeground, t) ??
          brandMarkForeground,
      brandMarkAccent:
          Color.lerp(brandMarkAccent, other.brandMarkAccent, t) ??
          brandMarkAccent,
      supportText: Color.lerp(supportText, other.supportText, t) ?? supportText,
      softShadow: Color.lerp(softShadow, other.softShadow, t) ?? softShadow,
    );
  }
}

extension LunaThemeContext on BuildContext {
  LunaTheme get lunaTheme => Theme.of(this).extension<LunaTheme>()!;
}
