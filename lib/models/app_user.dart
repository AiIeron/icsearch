import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String firstName;
  final String lastName;
  final String? photoUrl;
  final String? googlePhotoUrl;
  final String phoneNumber;
  final String facebookLink;
  final int itemsHelpedCount;
  final bool darkMode;
  final bool notificationsEnabled;
  final List<String> readNotificationIds;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.firstName,
    required this.lastName,
    this.photoUrl,
    this.googlePhotoUrl,
    this.phoneNumber = '',
    this.facebookLink = '',
    this.itemsHelpedCount = 0,
    this.darkMode = false,
    this.notificationsEnabled = true,
    this.readNotificationIds = const [],
    this.createdAt,
  });

  String get shortFirstName {
    final trimmed = firstName.trim();
    if (trimmed.isEmpty) {
      final parts = displayName.trim().split(RegExp(r'\s+'));
      return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Thomasian';
    }
    return trimmed.split(RegExp(r'\s+')).first;
  }

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser.fromMap(doc.id, data);
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    final rawPhoto = (data['photoUrl'] as String? ?? '').trim();
    final rawGooglePhoto = (data['googlePhotoUrl'] as String? ?? '').trim();
    final resolvedPhoto = rawPhoto.isNotEmpty
        ? rawPhoto
        : (rawGooglePhoto.isNotEmpty ? rawGooglePhoto : null);

    return AppUser(
      uid: uid,
      email: (data['email'] ?? '') as String,
      displayName: (data['displayName'] ?? '') as String,
      firstName: (data['firstName'] ?? '') as String,
      lastName: (data['lastName'] ?? '') as String,
      photoUrl: resolvedPhoto,
      googlePhotoUrl: rawGooglePhoto.isNotEmpty ? rawGooglePhoto : null,
      phoneNumber: (data['phoneNumber'] ?? '') as String,
      facebookLink: (data['facebookLink'] ?? '') as String,
      itemsHelpedCount: (data['itemsHelpedCount'] as num?)?.toInt() ?? 0,
      darkMode: (data['darkMode'] as bool?) ?? false,
      notificationsEnabled: (data['notificationsEnabled'] as bool?) ?? true,
      readNotificationIds: (data['readNotificationIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList(growable: false) ??
          const [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
