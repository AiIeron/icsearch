import 'dart:convert';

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

  // Signs in with Google and enforces the @ust.edu.ph domain restriction.
  Future<AppUser> signInWithUstGoogle() async {
    UserCredential credential;
    String? rawGoogleIdToken;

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

      rawGoogleIdToken = googleUser.authentication.idToken;
      final authz = await googleUser.authorizationClient
          .authorizationForScopes(const ['email', 'profile']);
      final oauthCred = GoogleAuthProvider.credential(
        idToken: rawGoogleIdToken,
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

    final googleClaims = _extractGoogleProfileClaims(
      credential,
      rawGoogleIdToken: rawGoogleIdToken,
    );
    return _syncUserProfile(user, profileClaims: googleClaims);
  }

  static Map<String, dynamic> _extractGoogleProfileClaims(
    UserCredential credential, {
    String? rawGoogleIdToken,
  }) {
    final claims = <String, dynamic>{};
    final profile = credential.additionalUserInfo?.profile;
    if (profile != null) {
      claims.addAll(profile);
    }
    if (rawGoogleIdToken != null && rawGoogleIdToken.isNotEmpty) {
      final parts = rawGoogleIdToken.split('.');
      if (parts.length == 3) {
        try {
          final payload = utf8.decode(
            base64Url.decode(base64Url.normalize(parts[1])),
          );
          final decoded = jsonDecode(payload);
          if (decoded is Map<String, dynamic>) {
            for (final entry in decoded.entries) {
              claims.putIfAbsent(entry.key, () => entry.value);
            }
          }
        } catch (_) {
          // Ignore malformed JWT payloads and rely on Firebase user fields.
        }
      }
    }
    return claims;
  }

  static String? resolveGooglePhotoUrl(
    User firebaseUser, {
    String? fallbackPicture,
  }) {
    final direct = firebaseUser.photoURL?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    for (final info in firebaseUser.providerData) {
      final candidate = info.photoURL?.trim();
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
    final fallback = fallbackPicture?.trim();
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return null;
  }

  Future<AppUser> _syncUserProfile(
    User firebaseUser, {
    Map<String, dynamic> profileClaims = const {},
  }) async {
    final docRef = _firestore.collection('users').doc(firebaseUser.uid);
    final snapshot = await docRef.get();

    final email = (firebaseUser.email ?? '').trim();
    final googleFirst =
        (profileClaims['given_name'] as String? ?? '').trim();
    final googleLast =
        (profileClaims['family_name'] as String? ?? '').trim();
    final googleName = (profileClaims['name'] as String? ?? '').trim();

    final rawDisplay = (firebaseUser.displayName ?? '').trim();
    final fallbackName = email.contains('@')
        ? email.split('@').first.replaceAll('.', ' ').toUpperCase()
        : 'THOMASIAN USER';
    final displayName = rawDisplay.isNotEmpty
        ? rawDisplay
        : (googleName.isNotEmpty ? googleName : fallbackName);
    final googlePhoto = resolveGooglePhotoUrl(
      firebaseUser,
      fallbackPicture: profileClaims['picture'] as String?,
    );

    final parts =
        displayName.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final fallbackFirst = parts.length > 1
        ? parts.sublist(0, parts.length - 1).join(' ')
        : (parts.isNotEmpty ? parts.first : displayName);
    final fallbackLast = parts.length > 1 ? parts.last : '';

    final hasGoogleSplit = googleFirst.isNotEmpty || googleLast.isNotEmpty;
    final resolvedFirst = hasGoogleSplit ? googleFirst : fallbackFirst;
    final resolvedLast = hasGoogleSplit ? googleLast : fallbackLast;

    if (!snapshot.exists) {
      final newUser = {
        'uid': firebaseUser.uid,
        'email': email,
        'displayName': displayName,
        'firstName': resolvedFirst,
        'lastName': resolvedLast,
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
      if (hasGoogleSplit) {
        updates['firstName'] = resolvedFirst;
        updates['lastName'] = resolvedLast;
      } else {
        if ((existing['firstName'] as String? ?? '').isEmpty) {
          updates['firstName'] = resolvedFirst;
        }
        if ((existing['lastName'] as String? ?? '').isEmpty) {
          updates['lastName'] = resolvedLast;
        }
      }
      if (googlePhoto != null) {
        final existingPhoto = (existing['photoUrl'] as String? ?? '').trim();
        final prevGooglePhoto =
            (existing['googlePhotoUrl'] as String? ?? '').trim();
        updates['googlePhotoUrl'] = googlePhoto;
        if (existingPhoto.isEmpty || existingPhoto == prevGooglePhoto) {
          updates['photoUrl'] = googlePhoto;
        }
      }
      await docRef.update(updates);
      final fresh = await docRef.get();
      return AppUser.fromFirestore(fresh);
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
