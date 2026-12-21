import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Prevent unnecessary object creation.
  AppTheme._();

  // Application colours.
  static const Color forestGreen = Color(0xFF173F38);
  static const Color teal = Color(0xFF4B9187);
  static const Color warmIvory = Color(0xFFF5F2EB);
  static const Color softGreen = Color(0xFFE8F1EB);

  static const Color textPrimary = Color(0xFF292D29);
  static const Color textSecondary = Color(0xFF89918B);

  static const Color positiveGreen = Color(0xFF347454);
  static const Color positiveBackground = Color(0xFFE8F4EC);

  static const Color negativeRed = Color(0xFFB35F55);
  static const Color negativeBackground = Color(0xFFFAECE9);

  static const Color borderColor = Color(0xFFE5EAE3);

  // Main application theme.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme:
          ColorScheme.fromSeed(
            seedColor: forestGreen,
            brightness: Brightness.light,
          ).copyWith(
            primary: forestGreen,
            onPrimary: Colors.white,
            secondary: teal,
            surface: Colors.white,
          ),

      scaffoldBackgroundColor: warmIvory,

      // Default text styles.
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: forestGreen,
          letterSpacing: -0.8,
        ),

        headlineMedium: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: forestGreen,
        ),

        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: forestGreen,
        ),

        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),

        bodyLarge: TextStyle(fontSize: 14, color: textPrimary, height: 1.5),

        bodyMedium: TextStyle(fontSize: 12, color: textSecondary, height: 1.5),

        bodySmall: TextStyle(fontSize: 10, color: textSecondary),

        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),

      // App bar styling.
      appBarTheme: const AppBarTheme(
        backgroundColor: warmIvory,
        foregroundColor: forestGreen,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: forestGreen,
        ),
      ),

      // Text fields.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        hintStyle: const TextStyle(color: textSecondary, fontSize: 13),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: negativeRed),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: negativeRed, width: 1.5),
        ),
      ),

      // Primary buttons.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: forestGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: forestGreen.withValues(alpha: 0.4),
          disabledForegroundColor: Colors.white70,

          minimumSize: const Size.fromHeight(50),

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),

      // Secondary buttons.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: forestGreen,

          side: const BorderSide(color: borderColor),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),

      // Text buttons.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: teal,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // Dialog styling.
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: const TextStyle(
          color: forestGreen,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: textSecondary,
          fontSize: 13,
          height: 1.5,
        ),
      ),

      // Floating notifications.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: forestGreen,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      dividerColor: borderColor,
    );
  }
}
