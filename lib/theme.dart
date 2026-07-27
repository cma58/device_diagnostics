import 'package:flutter/material.dart';

/// Centrale bedrijfsinstellingen + thema voor QuickScan.
class AppConfig {
  /// Pas dit aan naar de naam van het reparatiebedrijf.
  static const String companyName = 'QuickScan Reparatie';
}

class AppColors {
  static const Color green = Color(0xFF2E7D32);
  static const Color red = Color(0xFFC62828);
  static const Color orange = Color(0xFFEF6C00);
  static const Color grey = Color(0xFF757575);
  static const Color bg = Colors.white;
}

ThemeData buildQuickScanTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Colors.black87,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    // Duidelijk zichtbare focus-markering voor bediening met de volumeknoppen.
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        side: _focusRing(null),
        overlayColor: _focusOverlay(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        // Behoud een normale rand; dik blauw wanneer gemarkeerd.
        side: _focusRing(const BorderSide(color: Color(0xFFBDBDBD))),
        overlayColor: _focusOverlay(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(overlayColor: _focusOverlay()),
    ),
  );
}

const _focusBlue = Color(0xFF1565C0);

/// Dikke blauwe rand bij focus; anders [normal] (mag null zijn).
WidgetStateProperty<BorderSide?> _focusRing(BorderSide? normal) {
  return WidgetStateProperty.resolveWith<BorderSide?>((states) {
    if (states.contains(WidgetState.focused)) {
      return const BorderSide(color: _focusBlue, width: 4);
    }
    return normal;
  });
}

/// Sterke overlay-tint bij focus; andere statussen vallen op de standaard terug.
WidgetStateProperty<Color?> _focusOverlay() {
  return WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.focused)) {
      return _focusBlue.withValues(alpha: 0.28);
    }
    return null;
  });
}
