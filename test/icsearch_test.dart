import 'package:flutter_test/flutter_test.dart';
import 'package:icsearch/models/app_user.dart';
import 'package:icsearch/services/auth_service.dart';
import 'package:icsearch/viewmodels/auth_viewmodel.dart';
import 'package:icsearch/views/auth/login_view.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthService implements AuthService {
  final bool rejectDomain;

  _FakeAuthService({this.rejectDomain = false});

  @override
  Future<AppUser> signInWithUstGoogle() async {
    if (rejectDomain) {
      throw const UstDomainException('student@gmail.com');
    }
    return const AppUser(
      uid: 'u1',
      email: 'student.cics@ust.edu.ph',
      displayName: 'Rob Aileron Dela Rosa',
      firstName: 'Rob',
      lastName: 'Dela Rosa',
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> ensureCurrentUserDocument() async {}

  @override
  Stream<Never> get authStateChanges => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Auth MVVM & UST Domain Check', () {
    test('accepts @ust.edu.ph emails and rejects other domains', () {
      expect(
        AuthViewModel.isUstEmail('robaileron.delarosa.cics@ust.edu.ph'),
        isTrue,
      );
      expect(AuthViewModel.isUstEmail('STUDENT@UST.EDU.PH'), isTrue);
      expect(AuthViewModel.isUstEmail('user@gmail.com'), isFalse);
      expect(AuthViewModel.isUstEmail('user@ust.edu.ph.fake.com'), isFalse);
      expect(AuthViewModel.isUstEmail(null), isFalse);
    });

    testWidgets('LoginView shows UST Account Required prompt on non-UST login',
        (tester) async {
      final authVm = AuthViewModel(
        authService: _FakeAuthService(rejectDomain: true),
      );
      addTearDown(authVm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: LoginView(viewModel: authVm)),
      );

      expect(find.text('Login with Google'), findsOneWidget);
      await tester.tap(find.text('Login with Google'));
      await tester.pumpAndSettle();

      expect(find.text('UST Account Required'), findsOneWidget);
      expect(find.textContaining('student@gmail.com'), findsOneWidget);
    });
  });
}
