import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

// Custody/availability status of a reported found item.
enum ItemStatus {
  onHand('On hand', 'on_hand'),
  techBooth('Tech Booth', 'tech_booth'),
  returned('Returned', 'returned');

  final String defaultLabel;
  final String storageKey;
  const ItemStatus(this.defaultLabel, this.storageKey);

  static ItemStatus fromStorage(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    return switch (normalized) {
      'returned' => ItemStatus.returned,
      'tech_booth' || 'techbooth' => ItemStatus.techBooth,
      _ => ItemStatus.onHand,
    };
  }

  static ItemStatus fromReportLabel(String label) {
    if (label == 'Returned') return ItemStatus.returned;
    if (label.toLowerCase().contains('tech booth')) return ItemStatus.techBooth;
    return ItemStatus.onHand;
  }

  Color get backgroundColor => switch (this) {
        ItemStatus.returned => AppColors.statusReturnedBg,
        ItemStatus.onHand => AppColors.statusOnHandBg,
        ItemStatus.techBooth => AppColors.statusTechBoothBg,
      };

  Color get textColor => switch (this) {
        ItemStatus.returned => AppColors.statusReturnedText,
        ItemStatus.onHand => AppColors.statusOnHandText,
        ItemStatus.techBooth => AppColors.statusTechBoothText,
      };
}

// Model representing a reported found item stored in Firestore.
class FoundItem {
  final String id;
  final String name;
  final String category;
  final String roomNumber;
  final DateTime dateFound;
  final String statusLabel;
  final ItemStatus status;
  final String posterId;
  final String posterName;
  final String posterEmail;
  final String? posterPhotoUrl;
  final int claimRequestCount;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? returnedAt;
  final DateTime? archivedAt;

  const FoundItem({
    required this.id,
    required this.name,
    required this.category,
    required this.roomNumber,
    required this.dateFound,
    required this.statusLabel,
    required this.status,
    required this.posterId,
    required this.posterName,
    required this.posterEmail,
    this.posterPhotoUrl,
    this.claimRequestCount = 0,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
    this.returnedAt,
    this.archivedAt,
  });

  bool isAutoArchivedAt([DateTime? now]) {
    if (status != ItemStatus.returned) return false;
    final reference = returnedAt ?? updatedAt ?? createdAt;
    if (reference == null) return false;
    return (now ?? DateTime.now()).difference(reference) >=
        kAutoArchiveDuration;
  }

  bool get isAutoArchived => isAutoArchivedAt();
  bool get isArchivedOrExpired => isArchived || isAutoArchived;

  DateTime? get effectiveArchivedAt {
    if (archivedAt != null) return archivedAt;
    if (!isAutoArchived) return null;
    final reference = returnedAt ?? updatedAt ?? createdAt;
    return reference?.add(kAutoArchiveDuration);
  }

  // Matches a generic icon associated with item category.
  static IconData iconForCategory(String category) {
    return switch (category.trim().toLowerCase()) {
      'laptops' => Icons.laptop_mac_outlined,
      'tablets' => Icons.tablet_mac_outlined,
      'phones' => Icons.smartphone_outlined,
      'wallets' => Icons.account_balance_wallet_outlined,
      'ids' => Icons.badge_outlined,
      'keys' => Icons.vpn_key_outlined,
      'headphones' => Icons.headphones_outlined,
      'peripherals' => Icons.mouse_outlined,
      'tumblers' => Icons.local_drink_outlined,
      'bags' => Icons.backpack_outlined,
      'clothing' => Icons.checkroom_outlined,
      _ => Icons.inventory_2_outlined,
    };
  }

  IconData get placeholderIcon => iconForCategory(category);

  factory FoundItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return FoundItem.fromMap(doc.id, doc.data() ?? const {});
  }

  factory FoundItem.fromMap(String id, Map<String, dynamic> data) {
    final status = ItemStatus.fromStorage(data['status'] as String?);
    final rawStatusLabel = (data['statusLabel'] as String? ?? '').trim();
    final dateTimestamp = data['dateFound'];
    final createdTimestamp = data['createdAt'];
    final updatedTimestamp = data['updatedAt'];
    final returnedTimestamp = data['returnedAt'];
    final archivedTimestamp = data['archivedAt'];

    return FoundItem(
      id: id,
      name: (data['name'] ?? '') as String,
      category: (data['category'] ?? 'Others') as String,
      roomNumber: (data['roomNumber'] ?? '') as String,
      dateFound: dateTimestamp is Timestamp
          ? dateTimestamp.toDate()
          : (createdTimestamp is Timestamp
                ? createdTimestamp.toDate()
                : DateTime.now()),
      statusLabel: rawStatusLabel.isEmpty ? status.defaultLabel : rawStatusLabel,
      status: status,
      posterId: (data['posterId'] ?? '') as String,
      posterName: (data['posterName'] ?? 'Thomasian') as String,
      posterEmail: (data['posterEmail'] ?? '') as String,
      posterPhotoUrl: data['posterPhotoUrl'] as String?,
      claimRequestCount: (data['claimRequestCount'] as num?)?.toInt() ?? 0,
      isArchived: (data['isArchived'] as bool?) ?? false,
      createdAt: createdTimestamp is Timestamp ? createdTimestamp.toDate() : null,
      updatedAt: updatedTimestamp is Timestamp ? updatedTimestamp.toDate() : null,
      returnedAt:
          returnedTimestamp is Timestamp ? returnedTimestamp.toDate() : null,
      archivedAt:
          archivedTimestamp is Timestamp ? archivedTimestamp.toDate() : null,
    );
  }
}

// Review state of a claim request submitted for a found item.
enum ClaimStatus {
  pending('Pending', 'pending'),
  approved('Approved', 'approved'),
  rejected('Rejected', 'rejected');

  final String label;
  final String storageKey;
  const ClaimStatus(this.label, this.storageKey);

  static ClaimStatus fromStorage(String? value) {
    return switch ((value ?? '').trim().toLowerCase()) {
      'approved' => ClaimStatus.approved,
      'rejected' => ClaimStatus.rejected,
      _ => ClaimStatus.pending,
    };
  }

  Color get backgroundColor => switch (this) {
        ClaimStatus.pending => AppColors.statusPendingBg,
        ClaimStatus.approved => AppColors.statusReturnedBg,
        ClaimStatus.rejected => AppColors.statusTechBoothBg,
      };

  Color get textColor => switch (this) {
        ClaimStatus.pending => AppColors.statusPendingText,
        ClaimStatus.approved => AppColors.statusReturnedText,
        ClaimStatus.rejected => AppColors.statusTechBoothText,
      };
}

// Model representing an ownership verification or proof-of-claim submission.
class ClaimRequest {
  final String id;
  final String itemId;
  final String itemName;
  final String itemRoom;
  final String itemCategory;
  final String itemStatusLabel;
  final ItemStatus itemStatus;
  final String posterId;
  final String posterName;
  final String claimantId;
  final String claimantName;
  final String claimantEmail;
  final String? claimantPhotoUrl;
  final String contactInfo;
  final String? verificationDescription;
  final String? proofImageData;
  final ClaimStatus status;
  final String? rejectionReason;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? archivedAt;

  const ClaimRequest({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.itemRoom,
    required this.itemCategory,
    required this.itemStatusLabel,
    required this.itemStatus,
    required this.posterId,
    required this.posterName,
    required this.claimantId,
    required this.claimantName,
    required this.claimantEmail,
    this.claimantPhotoUrl,
    required this.contactInfo,
    this.verificationDescription,
    this.proofImageData,
    required this.status,
    this.rejectionReason,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
    this.archivedAt,
  });

  bool isAutoArchivedAt([DateTime? now]) {
    if (status == ClaimStatus.pending) return false;
    final reference = updatedAt ?? createdAt;
    if (reference == null) return false;
    return (now ?? DateTime.now()).difference(reference) >=
        kAutoArchiveDuration;
  }

  bool get isAutoArchived => isAutoArchivedAt();
  bool get isArchivedOrExpired => isArchived || isAutoArchived;

  DateTime? get effectiveArchivedAt {
    if (archivedAt != null) return archivedAt;
    if (!isAutoArchived) return null;
    final reference = updatedAt ?? createdAt;
    return reference?.add(kAutoArchiveDuration);
  }

  factory ClaimRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ClaimRequest.fromMap(doc.id, doc.data() ?? const {});
  }

  factory ClaimRequest.fromMap(String id, Map<String, dynamic> data) {
    final itemStatus = ItemStatus.fromStorage(data['itemStatus'] as String?);
    final created = data['createdAt'];
    final updated = data['updatedAt'];
    final archived = data['archivedAt'];

    return ClaimRequest(
      id: id,
      itemId: (data['itemId'] ?? '') as String,
      itemName: (data['itemName'] ?? '') as String,
      itemRoom: (data['itemRoom'] ?? '') as String,
      itemCategory: (data['itemCategory'] ?? 'Others') as String,
      itemStatusLabel:
          (data['itemStatusLabel'] ?? itemStatus.defaultLabel) as String,
      itemStatus: itemStatus,
      posterId: (data['posterId'] ?? '') as String,
      posterName: (data['posterName'] ?? 'Thomasian') as String,
      claimantId: (data['claimantId'] ?? '') as String,
      claimantName: (data['claimantName'] ?? 'Thomasian') as String,
      claimantEmail: (data['claimantEmail'] ?? '') as String,
      claimantPhotoUrl: data['claimantPhotoUrl'] as String?,
      contactInfo: (data['contactInfo'] ?? '') as String,
      verificationDescription: data['verificationDescription'] as String?,
      proofImageData: data['proofImageData'] as String?,
      status: ClaimStatus.fromStorage(data['status'] as String?),
      rejectionReason: data['rejectionReason'] as String?,
      isArchived: (data['isArchived'] as bool?) ?? false,
      createdAt: created is Timestamp ? created.toDate() : null,
      updatedAt: updated is Timestamp ? updated.toDate() : null,
      archivedAt: archived is Timestamp ? archived.toDate() : null,
    );
  }
}

// Model representing a room document under firestore collections `locations/{floor_XX}/rooms/{room}`.
class LocationRoom {
  final String docId;
  final String floorDocId;
  final String floorNo;
  final String roomId;
  final String roomType;

  const LocationRoom({
    required this.docId,
    required this.floorDocId,
    required this.floorNo,
    required this.roomId,
    required this.roomType,
  });

  // Formats codes like "1701" or "1706A" as "Room 1701".
  String get displayName =>
      RegExp(r'^\d').hasMatch(roomId) ? 'Room $roomId' : roomId;

  factory LocationRoom.fromFirestore({
    required String floorDocId,
    required String floorNo,
    required String docId,
    required Map<String, dynamic> data,
  }) {
    final resolvedFloor = floorNo.trim().isNotEmpty
        ? floorNo.trim()
        : floorDocId.replaceAll(RegExp(r'[^0-9]'), '');

    return LocationRoom(
      docId: docId,
      floorDocId: floorDocId,
      floorNo: resolvedFloor,
      roomId: (data['roomId'] ?? docId).toString().trim(),
      roomType: (data['roomType'] ?? '').toString().trim(),
    );
  }
}

// Notifications only store new messages and new claim requests on reports.
enum NotificationType {
  newMessage('new_message'),
  newClaimRequest('new_claim_request');

  final String storageKey;
  const NotificationType(this.storageKey);

  static NotificationType? fromStorage(String? value) {
    return switch ((value ?? '').trim().toLowerCase()) {
      'new_message' => NotificationType.newMessage,
      'new_claim_request' => NotificationType.newClaimRequest,
      _ => null,
    };
  }
}

// Notification entry scoped strictly to new messages and report claim requests.
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String subtitle;
  final String? itemId;
  final DateTime? createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.itemId,
    this.createdAt,
    this.isRead = false,
  });

  factory AppNotification.fromClaimRequest(
    ClaimRequest claim, {
    bool isRead = false,
  }) {
    final verb = claim.itemStatus == ItemStatus.techBooth
        ? 'submitted proof of claim'
        : 'requested to claim your item';
    return AppNotification(
      id: 'claim_${claim.id}',
      type: NotificationType.newClaimRequest,
      title: 'New request on ${claim.itemName}',
      subtitle: '${claim.claimantName} $verb • ${claim.itemRoom}',
      itemId: claim.itemId,
      createdAt: claim.createdAt,
      isRead: isRead,
    );
  }

  // Discards unsupported notification types so only messages and report requests are stored.
  static AppNotification? fromMap(String id, Map<String, dynamic> data) {
    final type = NotificationType.fromStorage(data['type'] as String?);
    if (type == null) return null;
    final created = data['createdAt'];
    return AppNotification(
      id: id,
      type: type,
      title: (data['title'] ?? '') as String,
      subtitle: (data['subtitle'] ?? '') as String,
      itemId: data['itemId'] as String?,
      createdAt: created is Timestamp ? created.toDate() : null,
      isRead: (data['isRead'] as bool?) ?? false,
    );
  }
}
