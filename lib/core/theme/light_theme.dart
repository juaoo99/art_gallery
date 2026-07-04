import 'package:art_gallery/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData lightMode = ThemeData(
  colorScheme: ColorScheme.light(
    surface: AppColors.background,
    primary: AppColors.textPrimary,
    secondary: AppColors.detail,
  ),
  textTheme: GoogleFonts.latoTextTheme(ThemeData.dark().textTheme),
);