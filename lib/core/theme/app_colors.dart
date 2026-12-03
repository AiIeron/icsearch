import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Exact Figma Variables
  static const Color mainTexts = Color(0xFF1D1B20); // Main Texts
  static const Color subText = Color(0xFF7D7D7D);   // Sub Text
  static const Color arrows = Color(0xFF363636);    // Arrows

  // Supporting Brand & UI Colors
  static const Color mainRed = Color(0xFFB61B30);
  static const Color accentGold = Color(0xFFF5A623);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Backgrounds & Surfaces
  static const Color scaffoldBackground = Color(0xFFF5F5F5);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color inputFillDisabled = Color(0xFFE0E0E0);
  static const Color imagePlaceholder = Color(0xFFD9D9D9);
  static const Color cardHeaderPlaceholder = Color(0xFFE2E0E0);

  // Dark Mode Surfaces
  static const Color darkScaffoldBackground = Color(0xFF141316);
  static const Color darkCardSurface = Color(0xFF211F24);
  static const Color darkBorder = Color(0xFF38353D);
  static const Color darkTextPrimary = Color(0xFFF2EFF4);
  static const Color darkTextSecondary = Color(0xFFB3AEB8);

  // Borders & Dividers
  static const Color borderLight = Color(0xFFE0E0E0);
  static const Color mapRoomBorder = Color(0xFFB5ADAD);
  static const Color mapSurfaceBg = Color(0xFFECEAEA);

  // Status Pills (matching Figma design specs)
  // Returned Statuses
  static const Color statusReturnedBg = Color(0xFF88E388);
  static const Color statusReturnedText = Color(0xFF0B5202);

  // On Hand Statuses
  static const Color statusOnHandBg = Color(0xFF9DDEFF);
  static const Color statusOnHandText = Color(0xFF076493);

  // Techbooth Statuses
  static const Color statusTechBoothBg = Color(0xFFEE7474);
  static const Color statusTechBoothText = Color(0xFF960000);

  // Claim Request Statuses
  static const Color statusPendingBg = Color(0xFFFFE082);
  static const Color statusPendingText = Color(0xFF7A4F01);
}
