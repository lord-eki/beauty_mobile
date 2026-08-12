import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary        = Color(0xFFB5477A);
  static const Color primaryLight   = Color(0xFFE891BB);
  static const Color primaryDark    = Color(0xFF7D1F50);
  static const Color primarySurface = Color(0xFFFAECF3);

  static const Color secondary      = Color(0xFFC9963A);
  static const Color secondaryLight = Color(0xFFEFCC8A);
  static const Color secondarySurface = Color(0xFFFBF5E6);

  static const Color success  = Color(0xFF2E7D52);
  static const Color warning  = Color(0xFFB76E00);
  static const Color error    = Color(0xFFC62828);
  static const Color info     = Color(0xFF1565C0);

  static const Color grey50   = Color(0xFFFAF9F8);
  static const Color grey100  = Color(0xFFF2F0EE);
  static const Color grey200  = Color(0xFFE5E2DE);
  static const Color grey400  = Color(0xFFADAAA5);
  static const Color grey600  = Color(0xFF6B6864);
  static const Color grey800  = Color(0xFF2C2B28);
  static const Color grey900  = Color(0xFF1A1917);

  static const Color darkSurface    = Color(0xFF1E1C1B);
  static const Color darkBackground = Color(0xFF141312);
  static const Color darkCard       = Color(0xFF252320);
}

class AppTextStyles {
  AppTextStyles._();

  static const String _font = 'Smooch Sans';

  static const TextStyle displayLg = TextStyle(
    fontFamily: _font, fontSize: 32, fontWeight: FontWeight.w700, height: 1.2,
  );
  static const TextStyle displaySm = TextStyle(
    fontFamily: _font, fontSize: 26, fontWeight: FontWeight.w700, height: 1.25,
  );
  static const TextStyle headingLg = TextStyle(
    fontFamily: _font, fontSize: 22, fontWeight: FontWeight.w600, height: 1.3,
  );
  static const TextStyle headingMd = TextStyle(
    fontFamily: _font, fontSize: 18, fontWeight: FontWeight.w600, height: 1.35,
  );
  static const TextStyle headingSm = TextStyle(
    fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4,
  );
  static const TextStyle bodyLg = TextStyle(
    fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w400, height: 1.6,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w400, height: 1.6,
  );
  static const TextStyle bodySm = TextStyle(
    fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w400, height: 1.5,
  );
  static const TextStyle label = TextStyle(
    fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: _font, fontSize: 11, fontWeight: FontWeight.w400, height: 1.4,
    letterSpacing: 0.2,
  );
  static const TextStyle button = TextStyle(
    fontFamily: _font, fontSize: 15, fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      error: AppColors.error,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.grey50,
      fontFamily: AppTextStyles._font,

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.grey900,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: AppColors.grey200,
        titleTextStyle: AppTextStyles.headingMd,
        centerTitle: false,
      ),

      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.grey200),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: AppTextStyles.button,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.button,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.grey100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.grey400),
        labelStyle: AppTextStyles.label,
        errorStyle: AppTextStyles.bodySm.copyWith(color: AppColors.error),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey400,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.grey100,
        selectedColor: AppColors.primarySurface,
        labelStyle: AppTextStyles.bodySm,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.grey200,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.primaryLight,
      secondary: AppColors.secondaryLight,
      error: const Color(0xFFEF9A9A),
      surface: AppColors.darkSurface,
      onPrimary: AppColors.grey900,
      onSecondary: AppColors.grey900,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      fontFamily: AppTextStyles._font,

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black26,
        titleTextStyle: AppTextStyles.headingMd.copyWith(color: Colors.white),
        centerTitle: false,
      ),

      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2E2C2A)),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: AppColors.grey900,
          textStyle: AppTextStyles.button,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E2C2A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.grey600),
      ),
    );
  }
}