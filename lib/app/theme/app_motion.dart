import 'package:flutter/animation.dart';

abstract final class AppMotion {
  static const Duration instant = Duration.zero;
  static const Duration micro = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration expressive = Duration(milliseconds: 420);
  static const Duration ambient = Duration(milliseconds: 1800);

  static const Curve calmEase = Curves.easeOutCubic;
  static const Curve tactileEase = Curves.easeOutBack;
  static const Curve silkEase = Cubic(0.2, 0.8, 0.2, 1);
}
