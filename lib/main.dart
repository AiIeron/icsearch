import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/responsive_shell.dart';
import 'core/widgets/user_avatar.dart';
import 'firebase_options.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/auth/login_view.dart';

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
            home: ResponsiveShell(
              child: LoginView(viewModel: _authViewModel),
            ),
          );
        }

        final photoUrl = AuthViewModel.resolveGooglePhotoUrl(firebaseUser);
        final displayName = (firebaseUser.displayName ?? '').trim().isNotEmpty
            ? firebaseUser.displayName!.trim()
            : (firebaseUser.email ?? 'Thomasian');

        return MaterialApp(
          title: 'ICSearch',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: ResponsiveShell(
            child: Scaffold(
              appBar: AppBar(title: const Text('ICSearch')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      UserAvatar(photoUrl: photoUrl, size: 84),
                      const SizedBox(height: 16),
                      Text(
                        displayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        firebaseUser.email ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.subText,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _authViewModel.signOut,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Logout'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
