import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette [cite: 103, 116, 117, 118, 119]
  static const Color primaryBlue = Color(0xFF6381B4);
  static const Color primaryPink = Color(0xFFD3386C);
  static const Color primaryOrange = Color(0xFFE49340);
  static const Color darkBlue = Color(0xFF2C3A57);

  // Secondary Palette [cite: 115]
  static const Color lightBlue = Color(0xFF4988ED);
  static const Color cream = Color(
    0xFFFFEAD1,
  ); // Approx for the light secondary

  // Section Specific Colors (To support your request for unique themes)
  static const Color foodSection = primaryOrange;
  static const Color kidsSection = primaryPink;
  static const Color entertainmentSection = primaryBlue;
  static const Color flightSection = lightBlue;
  static const Color familySection = darkBlue;
  static const Color parkingSection = Colors.teal;
}
