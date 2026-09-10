import 'package:flutter/material.dart';


class GradientBackground extends StatelessWidget
{
  const GradientBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context){
    return Container(
      decoration: const BoxDecoration(
      gradient:  LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEDE8F7),
          Color(0xFFFAF0F8),
          Color(0xFFFAEDE8)
        ],
        stops: [0.0,0.5,1.0]
      ),
    ),
    child: child,
    );
  }
}