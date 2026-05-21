import 'package:flutter/material.dart';

import '../../app/theme/luna_theme_extension.dart';

class LunaGradientBackground extends StatelessWidget {
  const LunaGradientBackground({required this.child, this.gradient, super.key});

  final Widget child;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient ?? context.lunaTheme.backgroundGradient,
      ),
      child: child,
    );
  }
}
