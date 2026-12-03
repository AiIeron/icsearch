import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

class UstDomainException implements Exception {
  final String? attemptedEmail;

  const UstDomainException([this.attemptedEmail]);

  @override
  String toString() {
    if (attemptedEmail != null && attemptedEmail!.isNotEmpty) {
      return 'Access denied for $attemptedEmail. Please sign in using your official @ust.edu.ph Google account.';
    }
    return 'Only University of Santo Tomas (@ust.edu.ph) Google accounts are allowed.';
  }
}

class AuthCancelledException implements Exception {
  const AuthCancelledException();

  @override
  String toString() => 'Google sign-in was cancelled.';
}

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  bool _googleInitialized = false;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  static bool isUstEmail(String? email) {
    if (email == null) return false;
    return email.trim().toLowerCase().endsWith(kUstEmailDomain);
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized || kIsWeb) return;
    await GoogleSignIn.instance.initialize(
      hostedDomain: 'ust.edu.ph',
    );
    _googleInitialized = true;
  }

  /// Signs in with Google and enforces the @ust.edu.ph domain restriction.
  Future<AppUser> signInWithUstGoogle() async {
    UserCredential credential;

    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile')
        ..setCustomParameters({
          'hd': 'ust.edu.ph',
          'prompt': 'select_account',
        });

      try {
        credential = await _auth.signInWithPopup(provider);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          throw const AuthCancelledException();
        }
        rethrow;
      }
    } else {
      await _ensureGoogleInitialized();
      late final GoogleSignInAccount googleUser;
      try {
        googleUser = await GoogleSignIn.instance.authenticate(
          scopeHint: const ['email', 'profile'],
        );
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled ||
            e.code == GoogleSignInExceptionCode.interrupted) {
          throw const AuthCancelledException();
        }
        rethrow;
      }

      if (!isUstEmail(googleUser.email)) {
        await GoogleSignIn.instance.signOut();
        throw UstDomainException(googleUser.email);
      }

      final idToken = googleUser.authentication.idToken;
      final authz = await googleUser.authorizationClient
          .authorizationForScopes(const ['email', 'profile']);
      final oauthCred = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: authz?.accessToken,
      );
      credential = await _auth.signInWithCredential(oauthCred);
    }

    final user = credential.user;
    if (user == null) {
      throw StateError('Authentication completed without a Firebase user.');
    }

    if (!isUstEmail(user.email)) {
      final badEmail = user.email;
      await signOut();
      throw UstDomainException(badEmail);
    }

    return _syncUserProfile(user);
  }

  static String? resolveGooglePhotoUrl(User firebaseUser) {
    final direct = firebaseUser.photoURL?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    for (final info in firebaseUser.providerData) {
      final candidate = info.photoURL?.trim();
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
    return null;
  }

  Future<AppUser> _syncUserProfile(User firebaseUser) async {
    final docRef = _firestore.collection('users').doc(firebaseUser.uid);
    final snapshot = await docRef.get();

    final email = (firebaseUser.email ?? '').trim();
    final rawDisplay = (firebaseUser.displayName ?? '').trim();
    final fallbackName = email.contains('@')
        ? email.split('@').first.replaceAll('.', ' ').toUpperCase()
        : 'THOMASIAN USER';
    final displayName = rawDisplay.isNotEmpty ? rawDisplay : fallbackName;
    final googlePhoto = resolveGooglePhotoUrl(firebaseUser);

    final parts = displayName.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final parsedFirst = parts.isNotEmpty ? parts.first : displayName;
    final parsedLast = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    if (!snapshot.exists) {
      final newUser = {
        'uid': firebaseUser.uid,
        'email': email,
        'displayName': displayName,
        'firstName': parsedFirst,
        'lastName': parsedLast,
        'photoUrl': googlePhoto,
        'googlePhotoUrl': googlePhoto,
        'phoneNumber': '',
        'facebookLink': '',
        'itemsHelpedCount': 0,
        'darkMode': false,
        'notificationsEnabled': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await docRef.set(newUser);
      final fresh = await docRef.get();
      return AppUser.fromFirestore(fresh);
    } else {
      final existing = snapshot.data() ?? {};
      final updates = <String, dynamic>{
        'email': email,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if ((existing['displayName'] as String? ?? '').isEmpty) {
        updates['displayName'] = displayName;
      }
      if ((existing['firstName'] as String? ?? '').isEmpty) {
        updates['firstName'] = parsedFirst;
      }
      if ((existing['lastName'] as String? ?? '').isEmpty) {
        updates['lastName'] = parsedLast;
      }
      if (googlePhoto != null) {
        updates['googlePhotoUrl'] = googlePhoto;
        if ((existing['photoUrl'] as String? ?? '').trim().isEmpty) {
          updates['photoUrl'] = googlePhoto;
        }
      }
      await docRef.update(updates);
      final fresh = await docRef.get();
      return AppUser.fromFirestore(fresh);
    }
  }

  /// Ensures a Firestore user document exists if a user was already signed in.
  Future<void> ensureCurrentUserDocument() async {
    final user = _auth.currentUser;
    if (user != null && isUstEmail(user.email)) {
      await _syncUserProfile(user);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    if (!kIsWeb) {
      try {
        await _ensureGoogleInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Ignore signOut errors if native session was already cleared.
      }
    }
  }
}
