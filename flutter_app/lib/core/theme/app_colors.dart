import 'package:flutter/material.dart';

/// Design tokens mirrored 1:1 from the Next.js frontend
/// (frontend/app/[locale]/globals.css, frontend/theme/tokens/*.ts).
class AppColors {
  AppColors._();

  /// Brand yellow.
  static const Color primary = Color(0xFFFDB604);

  /// App is dark-first; this is the default background.
  static const Color background = Color(0xFF0E0E0E);

  /// Foreground text on dark surfaces.
  static const Color foregroundDark = Color(0xFFFFFFFF);

  /// Foreground text on light surfaces.
  static const Color foregroundLight = Color(0xFF18181B);

  /// Secondary / error red.
  static const Color error = Color(0xFFDC2626);

  /// Destructive text red.
  static const Color red = Color(0xFFAE1819);

  /// Border / divider gray.
  static const Color gray = Color(0xFFE7E7EA);

  /// Muted text gray.
  static const Color gray2 = Color(0xFF71717A);

  /// Dark gray surface.
  static const Color gray3 = Color(0xFF333333);

  /// Light surface gray.
  static const Color gray4 = Color(0xFFF5F5F6);

  /// Info blue.
  static const Color blue = Color(0xFF1976D2);

  /// Success green.
  static const Color green = Color(0xFF16A34A);

  /// Ink used for text/icons placed on [primary] fills and on
  /// [primarySubtle] icon wells (2026 redesign: black on yellow).
  static const Color onPrimary = Color(0xFF0E0E0E);

  /// Mobile page background (light content surface).
  static const Color page = Color(0xFFF5F5F6);

  /// Card surface on [page].
  static const Color card = Colors.white;

  /// Dark chrome (app bar / bottom bar).
  static const Color chrome = Color(0xFF0E0E0E);

  /// Tinted brand surface (icon wells, pending pills). Figma: color/bg/brand-subtle.
  static const Color primarySubtle = Color(0xFFFFF6DB);

  /// Card surface in dark mode. Figma: neutral/850.
  static const Color cardDark = Color(0xFF1C1C1E);

  /// Link / accent text on light surfaces (e.g. "Change", "Forgot password").
  static const Color link = Color(0xFFB7860B);

  /// Faint hint/strikethrough gray.
  static const Color gray5 = Color(0xFFA1A1AA);

  /// Tinted status surfaces.
  static const Color successSubtle = Color(0xFFE8F7EE);
  static const Color errorSubtle = Color(0xFFFDECEC);
  static const Color infoSubtle = Color(0xFFEAF1FE);
}
