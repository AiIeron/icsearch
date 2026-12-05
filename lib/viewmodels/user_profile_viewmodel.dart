import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/firestore_service.dart';

// ViewModel managing current user's profile details and settings like dark mode and notifications, synced with Firestore.
class UserProfileViewModel extends ChangeNotifier {
  UserProfileViewModel({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
    FirestoreService? firestoreService,
    AppUser? initialUser,
  })  : _uid = uid,
        _initialGooglePhoto = (photoUrl ?? '').trim(),
        _firestoreService = firestoreService ?? FirestoreService() {
    final parsed = _splitDisplayName(displayName);
    final initialGoogle =
        _initialGooglePhoto.isNotEmpty ? _initialGooglePhoto : null;
    _user = initialUser ??
        AppUser(
          uid: uid,
          email: email,
          displayName: displayName,
          firstName: parsed.$1,
          lastName: parsed.$2,
          photoUrl: initialGoogle,
          googlePhotoUrl: initialGoogle,
        );

    if (initialUser == null && uid.isNotEmpty) {
      _sub = _firestoreService.watchUserProfile(uid).listen(
        (remoteUser) {
          if (remoteUser == null) {
            _backfillGooglePhoto(
              missingGoogleField: true,
              missingActivePhoto: true,
            );
            return;
          }
          _backfillGooglePhoto(
            missingGoogleField:
                (remoteUser.googlePhotoUrl ?? '').trim().isEmpty,
            missingActivePhoto: (remoteUser.photoUrl ?? '').trim().isEmpty,
          );
          _user = _mergeWithFallback(remoteUser);
          notifyListeners();
        },
        onError: (_) {},
      );
    }
  }

  final String _uid;
  final String _initialGooglePhoto;
  final FirestoreService _firestoreService;
  StreamSubscription<AppUser?>? _sub;
  bool _syncedDefaultPhoto = false;

  void _backfillGooglePhoto({
    required bool missingGoogleField,
    required bool missingActivePhoto,
  }) {
    if (_syncedDefaultPhoto ||
        _initialGooglePhoto.isEmpty ||
        (!missingGoogleField && !missingActivePhoto)) {
      return;
    }
    _syncedDefaultPhoto = true;
    _firestoreService
        .syncGoogleDefaultPhoto(
          uid: _uid,
          googlePhotoUrl: _initialGooglePhoto,
          updateActivePhoto: missingActivePhoto,
        )
        .catchError((_) {});
  }

  late AppUser _user;
  bool _isSaving = false;

  AppUser get user => _user;
  bool get isSaving => _isSaving;
  bool get darkMode => _user.darkMode;
  bool get notificationsEnabled => _user.notificationsEnabled;

  static (String, String) _splitDisplayName(String displayName) {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return ('Thomasian', '');
    if (parts.length == 1) return (parts.first, '');
    return (parts.sublist(0, parts.length - 1).join(' '), parts.last);
  }

  AppUser _mergeWithFallback(AppUser remote) {
    final remotePhoto = (remote.photoUrl ?? '').trim();
    final remoteGoogle = (remote.googlePhotoUrl ?? '').trim();
    final resolvedPhoto = remotePhoto.isNotEmpty
        ? remotePhoto
        : (remoteGoogle.isNotEmpty ? remoteGoogle : _user.photoUrl);
    final resolvedGoogle =
        remoteGoogle.isNotEmpty ? remoteGoogle : _user.googlePhotoUrl;
    final resolvedFirst = remote.firstName.trim().isNotEmpty
        ? remote.firstName
        : _user.firstName;
    final resolvedLast = remote.lastName.trim().isNotEmpty
        ? remote.lastName
        : _user.lastName;
    final resolvedDisplay = remote.displayName.trim().isNotEmpty
        ? remote.displayName
        : _user.displayName;

    return AppUser(
      uid: remote.uid.isNotEmpty ? remote.uid : _user.uid,
      email: remote.email.isNotEmpty ? remote.email : _user.email,
      displayName: resolvedDisplay,
      firstName: resolvedFirst,
      lastName: resolvedLast,
      photoUrl: resolvedPhoto,
      googlePhotoUrl: resolvedGoogle,
      phoneNumber: remote.phoneNumber,
      facebookLink: remote.facebookLink,
      itemsHelpedCount: remote.itemsHelpedCount,
      darkMode: remote.darkMode,
      notificationsEnabled: remote.notificationsEnabled,
      readNotificationIds: remote.readNotificationIds,
      createdAt: remote.createdAt ?? _user.createdAt,
    );
  }

  Future<void> saveProfile({
    required String phoneNumber,
    required String facebookLink,
    String? photoUrl,
  }) async {
    if (_isSaving) return;
    _isSaving = true;
    notifyListeners();

    try {
      await _firestoreService.updateUserProfile(
        uid: _uid,
        phoneNumber: phoneNumber,
        facebookLink: facebookLink,
        photoUrl: photoUrl,
      );
      _user = AppUser(
        uid: _user.uid,
        email: _user.email,
        displayName: _user.displayName,
        firstName: _user.firstName,
        lastName: _user.lastName,
        photoUrl: photoUrl ?? _user.photoUrl,
        googlePhotoUrl: _user.googlePhotoUrl,
        phoneNumber: phoneNumber.trim(),
        facebookLink: facebookLink.trim(),
        itemsHelpedCount: _user.itemsHelpedCount,
        darkMode: _user.darkMode,
        notificationsEnabled: _user.notificationsEnabled,
        readNotificationIds: _user.readNotificationIds,
        createdAt: _user.createdAt,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> setDarkMode(bool enabled) async {
    if (_user.darkMode == enabled) return;
    final previous = _user.darkMode;
    _user = _copyWithSettings(darkMode: enabled);
    notifyListeners();

    try {
      await _firestoreService.updateUserSettings(
        uid: _uid,
        darkMode: enabled,
      );
    } catch (_) {
      _user = _copyWithSettings(darkMode: previous);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_user.notificationsEnabled == enabled) return;
    final previous = _user.notificationsEnabled;
    _user = _copyWithSettings(notificationsEnabled: enabled);
    notifyListeners();

    try {
      await _firestoreService.updateUserSettings(
        uid: _uid,
        notificationsEnabled: enabled,
      );
    } catch (_) {
      _user = _copyWithSettings(notificationsEnabled: previous);
      notifyListeners();
      rethrow;
    }
  }

  AppUser _copyWithSettings({
    bool? darkMode,
    bool? notificationsEnabled,
  }) {
    return AppUser(
      uid: _user.uid,
      email: _user.email,
      displayName: _user.displayName,
      firstName: _user.firstName,
      lastName: _user.lastName,
      photoUrl: _user.photoUrl,
      googlePhotoUrl: _user.googlePhotoUrl,
      phoneNumber: _user.phoneNumber,
      facebookLink: _user.facebookLink,
      itemsHelpedCount: _user.itemsHelpedCount,
      darkMode: darkMode ?? _user.darkMode,
      notificationsEnabled:
          notificationsEnabled ?? _user.notificationsEnabled,
      readNotificationIds: _user.readNotificationIds,
      createdAt: _user.createdAt,
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
