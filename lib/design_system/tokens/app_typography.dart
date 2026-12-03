import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTypography {
  /// English -> Plus Jakarta Sans, Arabic -> Cairo.
  static TextTheme textTheme(TextTheme base, {required bool isArabic}) =>
      isArabic
          ? GoogleFonts.cairoTextTheme(base)
          : GoogleFonts.plusJakartaSansTextTheme(base);

  /// Numeric / code style (scores, IDs, timers).
  static TextStyle mono({double size = 14, Color? color, FontWeight? weight}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        color: color,
        fontWeight: weight,
      );

  static TextStyle arabicLabel({double size = 14, Color? color, FontWeight? weight}) =>
      GoogleFonts.cairo(fontSize: size, color: color, fontWeight: weight);
}
