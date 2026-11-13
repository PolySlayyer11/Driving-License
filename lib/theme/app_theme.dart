import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core palette — deep navy + electric gold accent
  static const Color navy = Color(0xFF0A1628);
  static const Color navyLight = Color(0xFF112240);
  static const Color navyMid = Color(0xFF1B3461);
  static const Color gold = Color(0xFFF5C518);
  static const Color goldLight = Color(0xFFFDD835);
  static const Color surface = Color(0xFFF0F4FF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0A1628);
  static const Color textSecondary = Color(0xFF5A6A8A);
  static const Color textLight = Color(0xFF8FA3C0);

  // Category colors — rich, saturated
  static const Color catGeneral = Color(0xFF2563EB);
  static const Color catEmergency = Color(0xFFDC2626);
  static const Color catTechnique = Color(0xFFD97706);
  static const Color catSign = Color(0xFF059669);
  static const Color catPriority = Color(0xFF7C3AED);

  static String _normalizeCategory(String category) {
    return category.trim().toLowerCase();
  }

  static Color categoryColor(String category) {
    switch (_normalizeCategory(category)) {
      case 'general':
        return catGeneral;
      case 'emergency':
        return catEmergency;
      case 'technique':
        return catTechnique;
      case 'sign':
        return catSign;
      case 'priority':
        return catPriority;
      default:
        return textSecondary;
    }
  }

  static String categoryLabel(String category) {
    switch (_normalizeCategory(category)) {
      case 'general':
        return 'ទូទៅ · General';
      case 'emergency':
        return 'សង្គ្រោះ · Emergency';
      case 'technique':
        return 'បច្ចេកទេស · Technique';
      case 'sign':
        return 'ផ្លាកសញ្ញា · Signs';
      case 'priority':
        return 'អាទិភាព · Priority';
      default:
        final normalized = category.trim();
        return normalized.isEmpty ? 'Unknown' : normalized;
    }
  }

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navyMid,
      brightness: Brightness.light,
    ),
    textTheme: GoogleFonts.notoSansKhmerTextTheme(),
    scaffoldBackgroundColor: surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.3,
      ),
    ),
  );
}