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
    return AppUser(
      uid: uid,
      email: (data['email'] ?? '') as String,
      displayName: (data['displayName'] ?? '') as String,
      firstName: (data['firstName'] ?? '') as String,
      lastName: (data['lastName'] ?? '') as String,
      photoUrl: (data['photoUrl'] as String?) ?? (data['googlePhotoUrl'] as String?),
      googlePhotoUrl: data['googlePhotoUrl'] as String?,
      phoneNumber: (data['phoneNumber'] ?? '') as String,
      facebookLink: (data['facebookLink'] ?? '') as String,
      itemsHelpedCount: (data['itemsHelpedCount'] as num?)?.toInt() ?? 0,
      darkMode: (data['darkMode'] as bool?) ?? false,
      notificationsEnabled: (data['notificationsEnabled'] as bool?) ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'firstName': firstName,
      'lastName': lastName,
      'photoUrl': photoUrl,
      'phoneNumber': phoneNumber,
      'facebookLink': facebookLink,
      'itemsHelpedCount': itemsHelpedCount,
      'darkMode': darkMode,
      'notificationsEnabled': notificationsEnabled,
    };
  }
}
