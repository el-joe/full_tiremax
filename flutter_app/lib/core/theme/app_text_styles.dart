import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type ramp mirrored 1:1 from the Figma text styles `TireMax/*`
/// (Readex Pro 400/500/600/700; the family is applied app-wide by [AppTheme]).
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _s(double size, FontWeight w, double lh) => TextStyle(
    fontSize: size,
    fontWeight: w,
    height: lh / size,
    color: AppColors.foregroundLight,
  );

  /// TireMax/Display — 28 / Bold / 36.
  static final TextStyle display = _s(28, FontWeight.w700, 36);

  /// TireMax/Title — 20 / Bold / 28.
  static final TextStyle title = _s(20, FontWeight.w700, 28);

  /// TireMax/Section — 16 / Bold / 24.
  static final TextStyle section = _s(16, FontWeight.w700, 24);

  /// TireMax/Body — 14 / Regular / 22.
  static final TextStyle body = _s(14, FontWeight.w400, 22);

  /// TireMax/Body Strong — 14 / Bold / 22.
  static final TextStyle bodyStrong = _s(14, FontWeight.w700, 22);

  /// TireMax/Label — 13 / Bold / 18.
  static final TextStyle label = _s(13, FontWeight.w700, 18);

  /// TireMax/Caption — 12 / Regular / 16.
  static final TextStyle caption = _s(
    12,
    FontWeight.w400,
    16,
  ).copyWith(color: AppColors.gray2);

  /// TireMax/Price — 18 / Bold / 24.
  static final TextStyle price = _s(18, FontWeight.w700, 24);
}

/// Effect styles mirrored from Figma.
class AppShadows {
  AppShadows._();

  /// TireMax/Card — y 2, blur 12, black 6%.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 2)),
  ];
}
