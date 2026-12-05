import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/found_item.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../../viewmodels/user_profile_viewmodel.dart';
import 'archive_lists_view.dart';

// Profile tab displaying the signed-in user's profile, contributions, and settings.
class ProfileView extends StatelessWidget {
  final UserProfileViewModel viewModel;
  final ActivityViewModel? activityViewModel;
  final Future<void> Function() onSignOut;
  final ValueChanged<ClaimRequest>? onMessagePoster;

  const ProfileView({
    super.key,
    required this.viewModel,
    this.activityViewModel,
    required this.onSignOut,
    this.onMessagePoster,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('profile_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('My Profile'),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final user = viewModel.user;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
            child: Column(
              children: [
                _ProfileCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      UserAvatar(
                        photoUrl: user.photoUrl,
                        size: 86,
                        backgroundColor: const Color(0xFFEAEAEA),
                        iconColor: AppColors.mainRed,
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName.toUpperCase(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize: 12,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _ProfileCard(
                  child: Column(
                    children: [
                      CardActionRow(
                        key: const ValueKey('profile_edit_row'),
                        icon: Icons.person_outline_rounded,
                        iconColor: AppColors.mainRed,
                        iconSize: 30,
                        iconTextGap: 22,
                        labelFontSize: 16,
                        labelFontWeight: FontWeight.w400,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 16,
                        ),
                        chevronSize: 24,
                        label: 'Edit Profile',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                EditProfileView(viewModel: viewModel),
                          ),
                        ),
                      ),
                      CardActionRow(
                        key: const ValueKey('profile_contributions_row'),
                        icon: Icons.description_outlined,
                        iconColor: AppColors.mainRed,
                        iconSize: 30,
                        iconTextGap: 22,
                        labelFontSize: 16,
                        labelFontWeight: FontWeight.w400,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 16,
                        ),
                        chevronSize: 24,
                        label: 'Your Contributions',
                        onTap: activityViewModel == null
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ContributionsView(
                                      viewModel: activityViewModel!,
                                    ),
                                  ),
                                ),
                      ),
                      CardActionRow(
                        key: const ValueKey('profile_claim_history_row'),
                        icon: Icons.inventory_2_outlined,
                        iconColor: AppColors.mainRed,
                        iconSize: 30,
                        iconTextGap: 22,
                        labelFontSize: 16,
                        labelFontWeight: FontWeight.w400,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 16,
                        ),
                        chevronSize: 24,
                        label: 'Claim History',
                        onTap: activityViewModel == null
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ClaimHistoryView(
                                      viewModel: activityViewModel!,
                                      currentUserName: user.displayName,
                                      currentUserEmail: user.email,
                                      onMessagePoster: onMessagePoster,
                                    ),
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _ProfileCard(
                  child: Column(
                    children: [
                      CardActionRow(
                        key: const ValueKey('profile_settings_row'),
                        icon: Icons.settings_outlined,
                        iconColor: AppColors.mainRed,
                        iconSize: 30,
                        iconTextGap: 22,
                        labelFontSize: 16,
                        labelFontWeight: FontWeight.w400,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 16,
                        ),
                        chevronSize: 24,
                        label: 'Settings',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SettingsView(viewModel: viewModel),
                          ),
                        ),
                      ),
                      CardActionRow(
                        key: const ValueKey('profile_logout_row'),
                        icon: Icons.logout_rounded,
                        iconColor: AppColors.mainRed,
                        iconSize: 30,
                        iconTextGap: 22,
                        labelFontSize: 16,
                        labelFontWeight: FontWeight.w400,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 16,
                        ),
                        chevronSize: 24,
                        label: 'Logout',
                        onTap: () async {
                          Navigator.of(context).pop();
                          await onSignOut();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _ProfileCard({
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }
}

// Edit Profile screen matching the Figma Edit Profile prototype.
class EditProfileView extends StatefulWidget {
  final UserProfileViewModel viewModel;

  const EditProfileView({
    super.key,
    required this.viewModel,
  });

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;
  late final TextEditingController _facebookController;
  String? _pendingPhotoUrl;

  @override
  void initState() {
    super.initState();
    final user = widget.viewModel.user;
    _phoneController = TextEditingController(
      text: _PhilippinePhoneFormatter.format(user.phoneNumber),
    );
    _facebookController = TextEditingController(text: user.facebookLink);
    _pendingPhotoUrl = user.photoUrl;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final dataUri = await ProofImageView.pickCompactJpegDataUri(
        maxWidth: 512,
        quality: 78,
      );
      if (dataUri == null || !mounted) return;
      setState(() => _pendingPhotoUrl = dataUri);
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Photo Update Failed',
        message: 'Could not select image. ($e)',
      );
    }
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final formattedDigits =
        _PhilippinePhoneFormatter.format(_phoneController.text);
    final normalizedPhone =
        formattedDigits.isEmpty ? '' : '+63 $formattedDigits';

    try {
      await widget.viewModel.saveProfile(
        phoneNumber: normalizedPhone,
        facebookLink: _facebookController.text,
        photoUrl: _pendingPhotoUrl,
      );
      if (!mounted) return;
      await AppPrompt.showSuccess(
        context,
        title: 'Profile Updated',
        message: 'Your profile changes have been saved.',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Save Failed',
        message: 'Could not save profile changes. ($e)',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.viewModel.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final readOnlyFill =
        isDark ? AppColors.darkBorder : AppColors.inputFillDisabled;
    final editableFill = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('edit_profile_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Edit Profile'),
        actions: [
          ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              if (widget.viewModel.isSaving) {
                return const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  ),
                );
              }
              return IconButton(
                key: const ValueKey('edit_profile_save_button'),
                tooltip: 'Save profile',
                icon: const Icon(Icons.check_rounded, size: 28),
                onPressed: _saveProfile,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 28, 18, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    UserAvatar(
                      photoUrl: _pendingPhotoUrl,
                      size: 148,
                      backgroundColor: const Color(0xFFEAEAEA),
                      iconColor: AppColors.mainRed,
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Material(
                        color: isDark
                            ? AppColors.darkCardSurface
                            : AppColors.cardSurface,
                        shape: CircleBorder(
                          side: BorderSide(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.borderLight,
                          ),
                        ),
                        elevation: 2,
                        child: InkWell(
                          key: const ValueKey('edit_profile_photo_button'),
                          onTap: _pickProfilePhoto,
                          customBorder: const CircleBorder(),
                          child: Padding(
                            padding: const EdgeInsets.all(11),
                            child: Icon(
                              Icons.camera_alt_outlined,
                              size: 24,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if ((user.googlePhotoUrl ?? '').trim().isNotEmpty &&
                  _pendingPhotoUrl != user.googlePhotoUrl) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    key: const ValueKey('edit_profile_reset_google_photo'),
                    onPressed: () =>
                        setState(() => _pendingPhotoUrl = user.googlePhotoUrl),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Use Google profile photo'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mainRed,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              const _ProfileFieldLabel('First Name'),
              const SizedBox(height: 6),
              TextFormField(
                key: const ValueKey('edit_profile_first_name'),
                initialValue: user.firstName.toUpperCase(),
                readOnly: true,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.subText,
                    ),
                decoration: InputDecoration(fillColor: readOnlyFill),
              ),
              const SizedBox(height: 14),
              const _ProfileFieldLabel('Last Name'),
              const SizedBox(height: 6),
              TextFormField(
                key: const ValueKey('edit_profile_last_name'),
                initialValue: user.lastName.toUpperCase(),
                readOnly: true,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.subText,
                    ),
                decoration: InputDecoration(fillColor: readOnlyFill),
              ),
              const SizedBox(height: 14),
              const _ProfileFieldLabel('Email'),
              const SizedBox(height: 6),
              TextFormField(
                key: const ValueKey('edit_profile_email'),
                initialValue: user.email,
                readOnly: true,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.subText,
                    ),
                decoration: InputDecoration(fillColor: readOnlyFill),
              ),
              const SizedBox(height: 14),
              const _ProfileFieldLabel('Phone Number'),
              const SizedBox(height: 6),
              TextFormField(
                key: const ValueKey('edit_profile_phone_input'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [_PhilippinePhoneFormatter()],
                decoration: InputDecoration(
                  hintText: '916 123 4567',
                  fillColor: editableFill,
                  prefixIconConstraints: const BoxConstraints(minWidth: 0),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '+63',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 1,
                          height: 20,
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.borderLight,
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (value) {
                  final digits = _PhilippinePhoneFormatter.normalizeDigits(
                    value ?? '',
                  );
                  if (digits.isEmpty) return null;
                  if (digits.length != 10 || !digits.startsWith('9')) {
                    return 'Enter a valid 10-digit PH mobile number (e.g. 916 123 4567).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const _ProfileFieldLabel('Facebook / Messenger Link'),
              const SizedBox(height: 6),
              TextFormField(
                key: const ValueKey('edit_profile_facebook_input'),
                controller: _facebookController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  hintText: 'e.g. https://www.facebook.com/username',
                  fillColor: editableFill,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Formats Philippine mobile numbers as `916 123 4567`, omitting leading `0`
// and stripping a pasted `+63` / `63` country code.
class _PhilippinePhoneFormatter extends TextInputFormatter {
  static String normalizeDigits(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('63') && digits.length > 10) {
      digits = digits.substring(2);
    }
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > 10) {
      digits = digits.substring(0, 10);
    }
    return digits;
  }

  static String format(String raw) {
    final digits = normalizeDigits(raw);
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = format(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ProfileFieldLabel extends StatelessWidget {
  final String text;

  const _ProfileFieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
    );
  }
}

// Settings screen with persisted Dark Mode and Notifications switches
// matching the Figma prototype.
class SettingsView extends StatelessWidget {
  final UserProfileViewModel viewModel;

  const SettingsView({
    super.key,
    required this.viewModel,
  });

  Future<void> _onToggleDarkMode(BuildContext context, bool value) async {
    try {
      await viewModel.setDarkMode(value);
    } catch (e) {
      if (!context.mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Settings Error',
        message: 'Could not update dark mode setting. ($e)',
      );
    }
  }

  Future<void> _onToggleNotifications(BuildContext context, bool value) async {
    try {
      await viewModel.setNotificationsEnabled(value);
    } catch (e) {
      if (!context.mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Settings Error',
        message: 'Could not update notification setting. ($e)',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('settings_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Settings'),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            children: [
              _SettingsToggleCard(
                icon: Icons.dark_mode_outlined,
                label: 'Dark Mode',
                switchKey: const ValueKey('settings_dark_mode_switch'),
                value: viewModel.darkMode,
                onChanged: (val) => _onToggleDarkMode(context, val),
              ),
              const SizedBox(height: 12),
              _SettingsToggleCard(
                icon: Icons.notifications_none_rounded,
                label: 'Notifications',
                switchKey: const ValueKey('settings_notifications_switch'),
                value: viewModel.notificationsEnabled,
                onChanged: (val) => _onToggleNotifications(context, val),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsToggleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Key switchKey;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggleCard({
    required this.icon,
    required this.label,
    required this.switchKey,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        isDark ? AppColors.darkCardSurface : AppColors.cardSurface;

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, size: 42, color: AppColors.mainRed),
          const SizedBox(width: 24),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w400,
                  ),
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.mainRed,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
