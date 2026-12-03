import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../core/widgets/user_avatar.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/main_shell_viewmodel.dart';
import '../chats/chats_view.dart';
import '../home/home_view.dart';
import '../map/cics_map_view.dart';
import '../my_reports/my_reports_view.dart';
import '../report/report_submission_view.dart';

// Main authenticated application shell hosting the 5 primary tabs
// and the floating bottom navigation bar.
class MainShellView extends StatefulWidget {
  final String displayName;
  final String email;
  final String? photoUrl;
  final Future<void> Function() onSignOut;
  final MainShellViewModel? shellViewModel;
  final HomeViewModel? homeViewModel;

  const MainShellView({
    super.key,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.onSignOut,
    this.shellViewModel,
    this.homeViewModel,
  });

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  late final MainShellViewModel _shellViewModel;
  late final HomeViewModel _homeViewModel;
  late final bool _ownsShellVm;
  late final bool _ownsHomeVm;

  @override
  void initState() {
    super.initState();
    _ownsShellVm = widget.shellViewModel == null;
    _ownsHomeVm = widget.homeViewModel == null;
    _shellViewModel = widget.shellViewModel ?? MainShellViewModel();
    _homeViewModel = widget.homeViewModel ?? HomeViewModel();
  }

  @override
  void dispose() {
    if (_ownsShellVm) _shellViewModel.dispose();
    if (_ownsHomeVm) _homeViewModel.dispose();
    super.dispose();
  }

  String get _firstName {
    final trimmed = widget.displayName.trim();
    if (trimmed.isEmpty) return 'Thomasian';
    final candidate = trimmed.split(RegExp(r'[\s.@]+')).first;
    return candidate.isEmpty ? 'Thomasian' : candidate;
  }

  void _showProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(
                  photoUrl: widget.photoUrl,
                  size: 68,
                  backgroundColor: const Color(0xFFEAEAEA),
                  iconColor: AppColors.mainRed,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.displayName,
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.email,
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await widget.onSignOut();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _shellViewModel,
      builder: (context, _) {
        return Stack(
          children: [
            IndexedStack(
              index: _shellViewModel.currentIndex,
              children: [
                HomeView(
                  viewModel: _homeViewModel,
                  firstName: _firstName,
                  photoUrl: widget.photoUrl,
                  onProfileTap: () => _showProfileSheet(context),
                ),
                const ChatsView(),
                const ReportSubmissionView(),
                const MyReportsView(),
                const CicsMapView(),
              ],
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: SafeArea(
                top: false,
                child: Material(
                  color: Colors.transparent,
                  child: FloatingNavBar(
                    currentTab: _shellViewModel.currentTab,
                    onTabSelected: _shellViewModel.selectTab,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
