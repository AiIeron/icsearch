import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Centered modal prompt helpers used for confirmations, notices, and errors
/// instead of bottom SnackBar popups.
class AppPrompt {
  AppPrompt._();

  static Future<void> showSuccess(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'OK',
  }) {
    return _show(
      context,
      icon: Icons.check_circle_rounded,
      iconColor: const Color(0xFF2E7D32),
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    );
  }

  static Future<void> showError(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'OK',
  }) {
    return _show(
      context,
      icon: Icons.error_outline_rounded,
      iconColor: AppColors.mainRed,
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    );
  }

  static Future<void> showInfo(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'OK',
  }) {
    return _show(
      context,
      icon: Icons.info_outline_rounded,
      iconColor: AppColors.mainRed,
      title: title,
      message: message,
      buttonLabel: buttonLabel,
    );
  }

  static Future<void> _show(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String buttonLabel,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}
