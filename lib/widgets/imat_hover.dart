import 'package:flutter/material.dart';

/// Darkens [color] on hover with a smooth transition.
class ImatHoverSurface extends StatefulWidget {
  const ImatHoverSurface({
    super.key,
    required this.color,
    required this.hoverColor,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.border,
    this.padding,
  });

  final Color color;
  final Color hoverColor;
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final BoxBorder? border;
  final EdgeInsetsGeometry? padding;

  @override
  State<ImatHoverSurface> createState() => _ImatHoverSurfaceState();
}

class _ImatHoverSurfaceState extends State<ImatHoverSurface> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: _hovered ? widget.hoverColor : widget.color,
            borderRadius: widget.borderRadius,
            border: widget.border,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

Color darken(Color color, [double amount = 0.12]) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
      .toColor();
}
