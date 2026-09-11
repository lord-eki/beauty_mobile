import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class GradientBackground extends StatelessWidget
{
  const GradientBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context){
    return Container(
      decoration: BoxDecoration(
      gradient:  LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.warmWhite,
          Color.lerp(AppColors.warmWhite, AppColors.peach, 0.55)!,
          Color.lerp(AppColors.warmWhite, AppColors.lavender, 0.5)!,
        ],
        stops: const [0.0,0.5,1.0]
      ),
    ),
    child: child,
    );
  }
}