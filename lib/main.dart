import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/common_widgets.dart';
import 'firebase_options.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/user_profile_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/shell/main_shell_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  final AuthViewModel? authViewModel;

  const MainApp({super.key, this.authViewModel});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final AuthViewModel _authViewModel;
  late final bool _ownsAuthVm;

  @override
  void initState() {
    super.initState();
    _ownsAuthVm = widget.authViewModel == null;
    _authViewModel = widget.authViewModel ?? AuthViewModel();
  }

  @override
  void dispose() {
    if (_ownsAuthVm) _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authViewModel.authStateChanges,
      builder: (context, authSnapshot) {
        final firebaseUser = authSnapshot.data;

        if (firebaseUser == null ||
            !AuthViewModel.isUstEmail(firebaseUser.email)) {
          if (firebaseUser != null &&
              !AuthViewModel.isUstEmail(firebaseUser.email)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _authViewModel.signOut();
            });
          }
          return MaterialApp(
            title: 'ICSearch',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            builder: (context, child) => ResponsiveShell(
              child: child ?? const SizedBox.shrink(),
            ),
            home: LoginView(viewModel: _authViewModel),
          );
        }

        final photoUrl = AuthViewModel.resolveGooglePhotoUrl(firebaseUser);
        final displayName = (firebaseUser.displayName ?? '').trim().isNotEmpty
            ? firebaseUser.displayName!.trim()
            : (firebaseUser.email ?? 'Thomasian');

        return _AuthenticatedMaterialApp(
          uid: firebaseUser.uid,
          displayName: displayName,
          email: firebaseUser.email ?? '',
          photoUrl: photoUrl,
          onSignOut: _authViewModel.signOut,
        );
      },
    );
  }
}

class _AuthenticatedMaterialApp extends StatefulWidget {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final Future<void> Function() onSignOut;

  const _AuthenticatedMaterialApp({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.onSignOut,
  });

  @override
  State<_AuthenticatedMaterialApp> createState() =>
      _AuthenticatedMaterialAppState();
}

class _AuthenticatedMaterialAppState extends State<_AuthenticatedMaterialApp> {
  late UserProfileViewModel _userProfileViewModel;

  @override
  void initState() {
    super.initState();
    _userProfileViewModel = _createProfileVm();
  }

  @override
  void didUpdateWidget(covariant _AuthenticatedMaterialApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid || oldWidget.photoUrl != widget.photoUrl) {
      _userProfileViewModel.dispose();
      _userProfileViewModel = _createProfileVm();
    }
  }

  UserProfileViewModel _createProfileVm() {
    return UserProfileViewModel(
      uid: widget.uid,
      email: widget.email,
      displayName: widget.displayName,
      photoUrl: widget.photoUrl,
    );
  }

  @override
  void dispose() {
    _userProfileViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _userProfileViewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'ICSearch',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _userProfileViewModel.darkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          builder: (context, child) => ResponsiveShell(
            child: child ?? const SizedBox.shrink(),
          ),
          home: MainShellView(
            uid: widget.uid,
            displayName: widget.displayName,
            email: widget.email,
            photoUrl: widget.photoUrl,
            onSignOut: widget.onSignOut,
            userProfileViewModel: _userProfileViewModel,
          ),
        );
      },
    );
  }
}
