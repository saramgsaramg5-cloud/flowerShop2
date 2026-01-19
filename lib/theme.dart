import 'package:flutter/material.dart'; // استيراد مكتبة Flutter الأساسية الخاصة بالتصميم

import 'package:google_fonts/google_fonts.dart'; // استيراد مكتبة Google Fonts لاستخدام خطوط احترافية

/// AppTheme
/// وهو مسؤول عن شكل التطبيق بالكامل
/// الألوان
/// الخطوط
/// أحجام النصوص
/// شكل الحقول (TextField)
/// شكل الأزرار
/// الهدف:
/// بدل ما نحدد الألوان والخطوط في كل صفحة
/// → نحددهم مرة واحدة هنا
/// وبقية التطبيق يستخدمهم تلقائيًا

class AppTheme {
  /// Lavender & Pinkish Palette (Redesigned)
  /// Primary: Deep Purple (للأزرار والعناوين البارزة)
  static const Color primaryColor =
      Color(0xFF6A1B9A); // Deep Purple 800 - Bold & Elegant
  static const Color primaryDark = Color(0xFF4A148C); // Purple 900
  static const Color primaryLight =
      Color(0xFFE1BEE7); // Lavender Pinkish (Purple 200)

  // Backgrounds: Calm & Comfortable
  static const Color backgroundColor =
      Color(0xFFFDFBFF); // Very subtle lavender tint (Warm White)
  static const Color surfaceColor =
      Color(0xFFF3E5F5); // Purple 50 (Softest Lavender)

  // Standard Colors
  static const Color errorColor = Color(0xFFE53935);
  static const Color textPrimary =
      Color(0xFF2D2D3A); // Dark Grey/Blueish - Softer than black
  static const Color textSecondary = Color(0xFF5C5C70);

  // Text Styles أنماط النصوص
  static TextStyle get headingStyle => GoogleFonts.outfit(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      );

  static TextStyle get subheadingStyle => GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      );

  static TextStyle get bodyStyle => GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: textSecondary,
        height: 1.5, // تباعد بين السطور
      );

  static TextStyle get buttonTextStyle => GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.5,
      );

  // Theme Data
  static ThemeData get lightTheme => ThemeData(
        // استخدام Material 3
        useMaterial3: true,
        primaryColor: primaryColor, // اللون الأساسي للتطبيق
        scaffoldBackgroundColor: backgroundColor, // لون خلفية الصفحات
        colorScheme: ColorScheme.fromSeed(
          /// نظام الألوان
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: primaryLight,
          surface: backgroundColor,
          error: errorColor,
          // Tone down the surface tint to keep it clean
          surfaceTint: Colors.transparent,
        ),

        /// أنماط النصوص العامة
        textTheme: TextTheme(
          displayLarge: headingStyle,
          bodyLarge: bodyStyle,
        ),

        /// تصميم حقول الإدخال (TextField)
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white, // White inputs on lavender bg look clean

          // المسافات داخل الحقل
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          // الشكل الافتراضي للحقل
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          // عند عدم التركيز
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: primaryLight.withValues(alpha: 0.5)),
          ),
          // عند التركيز على الحقل
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
          // عند وجود خطأ
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: errorColor, width: 1.5),
          ),
          // نمط نص التلميح (Hint)
          hintStyle: GoogleFonts.dmSans(color: Colors.grey[400]),
          prefixIconColor: primaryColor,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation:
                8, // More prominent shadow for "buttons prominent" request
            shadowColor: primaryColor.withValues(alpha: 0.4),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(20), // Softer, more feminine shape
            ),
            textStyle: buttonTextStyle,
          ),
        ),
      );
}
