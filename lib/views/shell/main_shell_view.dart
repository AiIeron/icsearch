import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../models/found_item.dart';
import '../../viewmodels/chats_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/main_shell_viewmodel.dart';
import '../../viewmodels/my_reports_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';
import '../../viewmodels/user_profile_viewmodel.dart';
import '../chats/chat_room_view.dart';
import '../chats/chats_view.dart';
import '../home/home_view.dart';
import '../map/cics_map_view.dart';
import '../my_reports/my_reports_view.dart';
import '../profile/profile_view.dart';
import '../report/report_submission_view.dart';

// Main authenticated application shell hosting the 5 primary tabs
// and the floating bottom navigation bar.
class MainShellView extends StatefulWidget {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final Future<void> Function() onSignOut;
  final MainShellViewModel? shellViewModel;
  final HomeViewModel? homeViewModel;
  final ChatsViewModel? chatsViewModel;
  final ReportViewModel? reportViewModel;
  final MyReportsViewModel? myReportsViewModel;
  final UserProfileViewModel? userProfileViewModel;

  const MainShellView({
    super.key,
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.onSignOut,
    this.shellViewModel,
    this.homeViewModel,
    this.chatsViewModel,
    this.reportViewModel,
    this.myReportsViewModel,
    this.userProfileViewModel,
  });

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  late final MainShellViewModel _shellViewModel;
  late final HomeViewModel _homeViewModel;
  late final ChatsViewModel _chatsViewModel;
  late final ReportViewModel _reportViewModel;
  late final MyReportsViewModel _myReportsViewModel;
  late final UserProfileViewModel _userProfileViewModel;
  late final bool _ownsShellVm;
  late final bool _ownsHomeVm;
  late final bool _ownsChatsVm;
  late final bool _ownsReportVm;
  late final bool _ownsMyReportsVm;
  late final bool _ownsUserProfileVm;

  @override
  void initState() {
    super.initState();
    _ownsShellVm = widget.shellViewModel == null;
    _ownsHomeVm = widget.homeViewModel == null;
    _ownsChatsVm = widget.chatsViewModel == null;
    _ownsReportVm = widget.reportViewModel == null;
    _ownsMyReportsVm = widget.myReportsViewModel == null;
    _ownsUserProfileVm = widget.userProfileViewModel == null;

    _shellViewModel = widget.shellViewModel ?? MainShellViewModel();
    _userProfileViewModel = widget.userProfileViewModel ??
        UserProfileViewModel(
          uid: widget.uid,
          email: widget.email,
          displayName: widget.displayName,
          photoUrl: widget.photoUrl,
        );
    _homeViewModel = widget.homeViewModel ??
        HomeViewModel(currentUserId: widget.uid);
    _chatsViewModel = widget.chatsViewModel ??
        ChatsViewModel(currentUserId: widget.uid);
    _reportViewModel = widget.reportViewModel ??
        ReportViewModel(
          userId: widget.uid,
          userName: widget.displayName,
          userEmail: widget.email,
          userPhotoUrl: widget.photoUrl,
          userPhotoUrlProvider: () => _userProfileViewModel.user.photoUrl,
        );
    _myReportsViewModel = widget.myReportsViewModel ??
        MyReportsViewModel(currentUserId: widget.uid);

    _userProfileViewModel.addListener(_syncReadNotifications);
    _syncReadNotifications();
  }

  void _syncReadNotifications() {
    _homeViewModel.syncReadNotificationIds(
      _userProfileViewModel.user.readNotificationIds,
    );
  }

  @override
  void dispose() {
    _userProfileViewModel.removeListener(_syncReadNotifications);
    if (_ownsShellVm) _shellViewModel.dispose();
    if (_ownsHomeVm) _homeViewModel.dispose();
    if (_ownsChatsVm) _chatsViewModel.dispose();
    if (_ownsReportVm) _reportViewModel.dispose();
    if (_ownsMyReportsVm) _myReportsViewModel.dispose();
    if (_ownsUserProfileVm) _userProfileViewModel.dispose();
    super.dispose();
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileView(
          viewModel: _userProfileViewModel,
          myReportsViewModel: _myReportsViewModel,
          onSignOut: widget.onSignOut,
          onMessagePoster: (claim) => _openChatForClaim(context, claim),
        ),
      ),
    );
  }

  Future<void> _openChatForItem(BuildContext context, FoundItem item) async {
    final user = _userProfileViewModel.user;
    try {
      final thread = await _chatsViewModel.openOrCreateForItem(
        item: item,
        seekerId: widget.uid,
        seekerName: user.displayName,
        seekerPhotoUrl: user.photoUrl,
      );
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatRoomView(
            thread: thread,
            currentUserId: widget.uid,
            currentUserName: user.displayName,
            currentUserEmail: user.email,
            currentUserPhotoUrl: user.photoUrl,
            myReportsViewModel: _myReportsViewModel,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Chat Unavailable',
        message: 'Could not open chat. ($e)',
      );
    }
  }

  Future<void> _openChatForClaim(
    BuildContext context,
    ClaimRequest claim,
  ) async {
    final user = _userProfileViewModel.user;
    try {
      final thread = await _chatsViewModel.openOrCreateForClaim(claim: claim);
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatRoomView(
            thread: thread,
            currentUserId: widget.uid,
            currentUserName: user.displayName,
            currentUserEmail: user.email,
            currentUserPhotoUrl: user.photoUrl,
            myReportsViewModel: _myReportsViewModel,
            initialClaim: claim,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Chat Unavailable',
        message: 'Could not open chat. ($e)',
      );
    }
  }

  void _openNotificationsPanel(BuildContext context) {
    AppPrompt.showNotificationsPanel(
      context,
      enabled: _userProfileViewModel.notificationsEnabled,
      listenable: _homeViewModel,
      notificationsBuilder: () => _homeViewModel.notifications,
      onMarkAllRead: _homeViewModel.markNotificationsRead,
      onNotificationTap: (notification) {
        _homeViewModel.markNotificationRead(notification.id);
        Navigator.of(context).pop();
        if (notification.type == NotificationType.newClaimRequest) {
          _shellViewModel.selectTab(NavTab.myReports);
        } else if (notification.type == NotificationType.newMessage) {
          _shellViewModel.selectTab(NavTab.chats);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _shellViewModel,
        _userProfileViewModel,
        _homeViewModel,
      ]),
      builder: (context, _) {
        final user = _userProfileViewModel.user;
        final notificationsEnabled = _userProfileViewModel.notificationsEnabled;
        final unreadBadge =
            notificationsEnabled ? _homeViewModel.unreadNotifications : 0;

        return Stack(
          children: [
            IndexedStack(
              index: _shellViewModel.currentIndex,
              children: [
                HomeView(
                  viewModel: _homeViewModel,
                  currentUserId: widget.uid,
                  currentUserName: user.displayName,
                  currentUserEmail: user.email,
                  firstName: user.shortFirstName,
                  photoUrl: user.photoUrl,
                  notificationsEnabled: notificationsEnabled,
                  onProfileTap: () => _openProfile(context),
                  onOpenMyReports: () =>
                      _shellViewModel.selectTab(NavTab.myReports),
                  onNotificationsTap: () => _openNotificationsPanel(context),
                  onOpenChats: () => _shellViewModel.selectTab(NavTab.chats),
                  onMessagePoster: (item) => _openChatForItem(context, item),
                ),
                ChatsView(
                  viewModel: _chatsViewModel,
                  currentUserName: user.displayName,
                  currentUserEmail: user.email,
                  currentUserPhotoUrl: user.photoUrl,
                  myReportsViewModel: _myReportsViewModel,
                ),
                ReportSubmissionView(
                  viewModel: _reportViewModel,
                  onBackToHome: () => _shellViewModel.selectTab(NavTab.home),
                  onSubmitted: () => _shellViewModel.selectTab(NavTab.home),
                ),
                MyReportsView(
                  viewModel: _myReportsViewModel,
                  currentUserName: user.displayName,
                  currentUserEmail: user.email,
                  photoUrl: user.photoUrl,
                  notificationsEnabled: notificationsEnabled,
                  unreadNotifications: unreadBadge,
                  onNotificationsTap: () => _openNotificationsPanel(context),
                  onProfileTap: () => _openProfile(context),
                  onMessagePoster: (claim) => _openChatForClaim(context, claim),
                  onMessageClaimant: (claim) =>
                      _openChatForClaim(context, claim),
                ),
                CicsMapView(
                  photoUrl: user.photoUrl,
                  unreadNotifications: unreadBadge,
                  onNotificationsTap: () => _openNotificationsPanel(context),
                  onProfileTap: () => _openProfile(context),
                ),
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
