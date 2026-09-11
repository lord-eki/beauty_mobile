import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Warm coral/cream palette 
  static const Color lavender     = Color(0xFFFBE7D8);
  static const Color peach        = Color(0xFFF9E4DC);
  static const Color mint         = Color(0xFFE1EEEA);
  static const Color softPink     = Color(0xFFFBE3DC);
  static const Color warmWhite    = Color(0xFFFFFBF7);

  // Primary — warm coral/orange
  static const Color primary      = Color(0xFFF3703F);
  static const Color primaryLight = Color(0xFFFFB088);
  static const Color primaryDark  = Color(0xFFC1531F);

  // Secondary — deep teal used for accent CTAs
  static const Color secondary    = Color(0xFF2F6D5E);

  // Neutrals
  static const Color textDark     = Color(0xFF2C231C);
  static const Color textMid      = Color(0xFF8A7A6E);
  static const Color textLight    = Color(0xFFC7BAAE);

  // Glass card surface
  static const Color glassWhite   = Color(0x99FFFFFF);  // white 60% opacity
  static const Color glassBorder  = Color(0x33FFFFFF);  // white 20% opacity

  // Semantic
  static const Color success      = Color(0xFF6BBFA3);
  static const Color error        = Color(0xFFE07070);
  static const Color warning      = Color(0xFFE8B86D);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3:        true,
      fontFamily:          'Nunito',
      scaffoldBackgroundColor: Colors.transparent,

      colorScheme: const ColorScheme.light(
        primary:          AppColors.primary,
        secondary:        AppColors.secondary,
        surface:          AppColors.warmWhite,
        error:            AppColors.error,
        onPrimary:        Colors.white,
        onSecondary:      Colors.white,
        onSurface:        AppColors.textDark,
        onSurfaceVariant: AppColors.textMid,
        outline:          AppColors.glassBorder,
        surfaceContainerHighest: AppColors.lavender,
      ),

      // App bar — transparent, 
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation:       0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textDark,
        titleTextStyle: TextStyle(
          fontFamily:  'Nunito',
          fontSize:    20,
          fontWeight:  FontWeight.w700,
          color:       AppColors.textDark,
        ),
        centerTitle: false,
      ),

      // Cards — glass morphism feel
      cardTheme: CardThemeData(
        color:     AppColors.glassWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
       
        ),
        shadowColor: AppColors.primary.withValues(alpha: 0.12),
        margin:    EdgeInsets.zero,
      ),

      // Elevated button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize:     const Size(double.infinity, 52),
          elevation:       0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily:  'Nunito',
            fontSize:    15,
            fontWeight:  FontWeight.w700,
          ),
        ),
      ),

      // Outlined button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize:     const Size(double.infinity, 52),
          side: const BorderSide(color: AppColors.primaryLight),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily:  'Nunito',
            fontSize:    15,
            fontWeight:  FontWeight.w600,
          ),
        ),
      ),

      // Input fields — frosted look
      inputDecorationTheme: InputDecorationTheme(
        filled:    true,
        fillColor: AppColors.lavender.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:   BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.08), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.primaryLight, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(
            color: AppColors.textLight, fontFamily: 'Nunito'),
        labelStyle: const TextStyle(
            color: AppColors.textMid, fontFamily: 'Nunito'),
      ),

      // Bottom nav — floating rounded pill
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:    AppColors.glassWhite,
        indicatorColor:     AppColors.lavender,
        labelTextStyle:     WidgetStateProperty.all(
          const TextStyle(
            fontFamily:  'Nunito',
            fontSize:    11,
            fontWeight:  FontWeight.w600,
            color:       AppColors.textMid,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primary, size: 22);
          }
          return const IconThemeData(color: AppColors.textLight, size: 22);
        }),
        elevation:    8,
        shadowColor:  AppColors.primary.withValues(alpha: 0.15),
        height:       64,
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lavender,
        selectedColor:   AppColors.primary,
        labelStyle: const TextStyle(
            fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),

      dividerTheme: const DividerThemeData(
        color:     Color(0x22000000),
        thickness: 0.5,
      ),

      textTheme: const TextTheme(
        headlineLarge:  TextStyle(fontFamily: 'Nunito', fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textDark),
        headlineMedium: TextStyle(fontFamily: 'Nunito', fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textDark),
        headlineSmall:  TextStyle(fontFamily: 'Nunito', fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark),
        titleLarge:     TextStyle(fontFamily: 'Nunito', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textDark),
        titleMedium:    TextStyle(fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textDark),
        titleSmall:     TextStyle(fontFamily: 'Nunito', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
        bodyLarge:      TextStyle(fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textDark),
        bodyMedium:     TextStyle(fontFamily: 'Nunito', fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textMid),
        bodySmall:      TextStyle(fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textLight),
        labelLarge:     TextStyle(fontFamily: 'Nunito', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMid),
      ),
    );
  }
}