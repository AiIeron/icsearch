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
        // App Bar Titles ("My Profile", "Edit Profile", "Claim History")
        titleMedium: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textOnPrimary,
        ),
        // Card Titles & Room Numbers ("1901", "ROB AILERON DELA ROSA")
        bodyLarge: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.mainTexts,
        ),
        // Subtitles & Body ("Let's find what you're looking for.", "Room No.")
        bodyMedium: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.subText,
        ),
        // Status Pills & Bottom Nav Labels ("Returned", "On hand", "Home")
        labelSmall: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.mainTexts,
        ),
      );
}