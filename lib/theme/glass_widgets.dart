import 'dart:ui';
import 'package:flutter/material.dart';

class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.borderRadius = 24, this.blur = 18, this.margin});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [BoxShadow(
          color: (dark ? Colors.black : const Color(0xFF496B58)).withValues(alpha: dark ? .2 : .07),
          blurRadius: 24, offset: const Offset(0, 10),
        )],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: surface.withValues(alpha: dark ? .72 : .78),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: (dark ? Colors.white : const Color(0xFF789584)).withValues(alpha: dark ? .16 : .24)),
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: dark
                  ? [Colors.white.withValues(alpha: .075), Colors.white.withValues(alpha: .018)]
                  : [Colors.white.withValues(alpha: .72), Colors.white.withValues(alpha: .22)],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(children: [
      Positioned(top: -100, right: -90, child: _Glow(color: dark ? const Color(0xFF315C4B) : const Color(0xFFD8E9D9))),
      Positioned(top: 280, left: -120, child: _Glow(color: dark ? const Color(0xFF5B432E) : const Color(0xFFF6E4C9))),
      Positioned.fill(child: child),
    ]);
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 55, sigmaY: 55),
      child: Container(width: 260, height: 260,
        decoration: BoxDecoration(color: color.withValues(alpha: .55), shape: BoxShape.circle)),
    ),
  );
}
