import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextTheme get textTheme => GoogleFonts.poppinsTextTheme().copyWith(
        // Screen Headings ("What's up, ROB!", "CICS Map", "My Reports")
        headlineMedium: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.mainTexts,
        ),
        // Section Headings ("Here's the most recent finds", "Active Reports")
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.mainTexts,
        ),
        // Dropdown items, list titles, and general medium titles
        titleMedium: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.mainTexts,
        ),
        // Card Titles & Room Numbers
        bodyLarge: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.mainTexts,
        ),
        // Subtitles & Body
        bodyMedium: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.subText,
        ),
        // Status Pills & Bottom Nav Labels
        labelSmall: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.mainTexts,
        ),
      );
}
