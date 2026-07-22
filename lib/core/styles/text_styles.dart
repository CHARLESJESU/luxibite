import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myfutureapp/core/utils/responsive.dart';
import '../constants/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle title = GoogleFonts.poppins(
    color: AppColors.white,
    fontWeight: FontWeight.bold,
    fontSize: 20.sp,
  );

  static TextStyle subtitle = GoogleFonts.poppins(
    color: AppColors.white70,
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
  );

  static TextStyle label = GoogleFonts.poppins(
    color: AppColors.muted,
    fontWeight: FontWeight.bold,
    fontSize: 11.sp,
    letterSpacing: 1.2,
  );

  static TextStyle input = GoogleFonts.poppins(
    color: AppColors.white,
    fontSize: 12.sp,
  );

  static TextStyle hint = GoogleFonts.poppins(
    color: AppColors.muted,
    fontSize: 11.sp,
  );

  static TextStyle button = GoogleFonts.poppins(
    color: AppColors.white,
    fontWeight: FontWeight.bold,
    fontSize: 14.sp,
  );

  static TextStyle link = GoogleFonts.poppins(
    color: AppColors.accent,
    fontWeight: FontWeight.w600,
    fontSize: 12.sp,
  );

  static TextStyle signUp = GoogleFonts.poppins(
    color: AppColors.accent,
    fontWeight: FontWeight.bold,
    fontSize: 12.sp,
  );

  static TextStyle normal = GoogleFonts.poppins(
    color: AppColors.muted,
    fontSize: 12.sp,
  );
}
