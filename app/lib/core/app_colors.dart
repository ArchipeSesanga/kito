import 'package:flutter/material.dart';

/// Kito brand colours. Use them by name anywhere: AppColors.gatePurple
abstract final class AppColors {
  // Brand colours (from the logo palette)
  static const gatePurple  = Color(0xFF5C3E94); // main colour: buttons, links
  static const deepPurple  = Color(0xFF412B6B); // app bars, dark sections
  static const sparkOrange = Color(0xFFF25912); // highlights, badges (not for text on white)
  static const night       = Color(0xFF211832); // main text, dark backgrounds
  static const white       = Color(0xFFFFFFFF);

  // Helpers
  static const mist    = Color(0xFFF4F1F8); // light background for boxes
  static const line    = Color(0xFFD9D3E3); // borders, dividers
  static const muted   = Color(0xFF5F5670); // secondary text
  static const success = Color(0xFF1E7A4F); // "Code is valid"
  static const danger  = Color(0xFFB3261E); // "Do not release"
}