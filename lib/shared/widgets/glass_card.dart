import 'dart:ui';

import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding =  const EdgeInsets.all(16),
    this.borderRadius = 20.0,
    this.opacity = 0.65
});

  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final double opacity;

  @override
  Widget build(BuildContext context){
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX:12, sigmaY:12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 1
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF9B8EC4).withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 4)
              )
            ]
          ),
          child: child,
        ),
      ),
    );
  }
}