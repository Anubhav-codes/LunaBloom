import 'package:flutter/material.dart';

import '../../app/theme/app_motion.dart';

class LunaPressable extends StatefulWidget {
  const LunaPressable({
    required this.child,
    required this.onPressed,
    this.borderRadius,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  State<LunaPressable> createState() => _LunaPressableState();
}

class _LunaPressableState extends State<LunaPressable> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) {
      return;
    }

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final borderRadius = widget.borderRadius ?? BorderRadius.circular(8);

    final content = AnimatedScale(
      scale: _isPressed && !reduceMotion ? 0.98 : 1,
      duration: reduceMotion ? AppMotion.instant : AppMotion.micro,
      curve: AppMotion.calmEase,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: widget.onPressed,
          onHighlightChanged: isEnabled ? _setPressed : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: widget.child,
          ),
        ),
      ),
    );

    if (widget.semanticLabel == null) {
      return content;
    }

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.semanticLabel,
      child: content,
    );
  }
}
