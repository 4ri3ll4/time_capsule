import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color navy = Color(0xFF1A2A3A);
  static const Color gold = Color(0xFFD4AF37);
  static const Color cream = Color(0xFFF9F6F0);
  static const Color inputBg = Color(0xFFF2EFE9);
  static const Color cardBg = Colors.white;

  static TextStyle get titleStyle => GoogleFonts.playfairDisplay(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: navy,
  );

  static TextStyle get subtitleStyle => GoogleFonts.inter(
    fontSize: 14,
    color: Colors.grey.shade600,
    fontStyle: FontStyle.italic,
  );

  static TextStyle get bodyStyle => GoogleFonts.inter(
    fontSize: 14,
    color: navy,
  );

  static TextStyle get labelStyle => GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: navy,
  );
}