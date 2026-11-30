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
              color: surface.withValues(alpha: dark ? .68 : .30),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: (dark ? Colors.white : const Color(0xFF789584)).withValues(alpha: dark ? .18 : .42)),
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: dark
                  ? [Colors.white.withValues(alpha: .075), Colors.white.withValues(alpha: .018)]
                  : [Colors.white.withValues(alpha: .58), Colors.white.withValues(alpha: .035)],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassTap extends StatefulWidget {
  const GlassTap({super.key, required this.onTap, required this.child, this.scale = .94});
  final VoidCallback onTap;
  final Widget child;
  final double scale;
  @override
  State<GlassTap> createState() => _GlassTapState();
}
class _GlassTapState extends State<GlassTap> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => _pressed = true),
    onTapCancel: () => setState(() => _pressed = false),
    onTapUp: (_) {
      setState(() => _pressed = false);
      widget.onTap();
    },
    child: AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: Duration(milliseconds: _pressed ? 90 : 240),
      curve: _pressed ? Curves.easeOut : Curves.elasticOut,
      child: widget.child,
    ),
  );
}

class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(children: [
      Positioned(top: -100, right: -90, child: _Glow(color: dark ? const Color(0xFF315C4B) : const Color(0xFFC5E5D0))),
      Positioned(top: 280, left: -120, child: _Glow(color: dark ? const Color(0xFF5B432E) : const Color(0xFFF3DDBB))),
      Positioned(bottom: 80, right: -130, child: _Glow(color: dark ? const Color(0xFF244B3B) : const Color(0xFFD7E8F0))),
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
      imageFilter: ImageFilter.blur(sigmaX: 72, sigmaY: 72),
      child: Container(width: 260, height: 260,
        decoration: BoxDecoration(color: color.withValues(alpha: .55), shape: BoxShape.circle)),
    ),
  );
}
