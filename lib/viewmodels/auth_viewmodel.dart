import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// ViewModel managing authentication state and @ust.edu.ph Google login.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  bool _isSigningIn = false;
  String? _errorMessage;
  bool _isDomainError = false;

  bool get isSigningIn => _isSigningIn;
  String? get errorMessage => _errorMessage;
  bool get isDomainError => _isDomainError;
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  static bool isUstEmail(String? email) => AuthService.isUstEmail(email);

  static String? resolveGooglePhotoUrl(User firebaseUser) =>
      AuthService.resolveGooglePhotoUrl(firebaseUser);

  Future<AppUser?> signInWithGoogle() async {
    if (_isSigningIn) return null;
    _isSigningIn = true;
    _errorMessage = null;
    _isDomainError = false;
    notifyListeners();

    try {
      return await _authService.signInWithUstGoogle();
    } on AuthCancelledException {
      _errorMessage = null;
      _isDomainError = false;
      return null;
    } on UstDomainException catch (e) {
      _errorMessage = e.toString();
      _isDomainError = true;
      return null;
    } catch (e) {
      _errorMessage = 'Sign-in failed. Please try again. ($e)';
      _isDomainError = false;
      return null;
    } finally {
      _isSigningIn = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _isDomainError = false;
    notifyListeners();
  }

  Future<void> ensureCurrentUserDocument() =>
      _authService.ensureCurrentUserDocument();

  Future<void> signOut() => _authService.signOut();
}
