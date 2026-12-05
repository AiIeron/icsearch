import 'package:cloud_firestore/cloud_firestore.dart';

import 'found_item.dart';

// Chat threads that are connected to a specific item (its reporter) and a seeker
class ChatThread {
  final String id;
  final String itemId;
  final String itemName;
  final String itemRoom;
  final String itemCategory;
  final ItemStatus itemStatus;
  final String itemStatusLabel;
  final String posterId;
  final String posterName;
  final String? posterPhotoUrl;
  final String seekerId;
  final String seekerName;
  final String? seekerPhotoUrl;
  final List<String> participants;
  final String lastMessage;
  final String lastMessageSenderId;
  final DateTime? lastMessageAt;
  final List<String> unreadBy;
  final List<String> hiddenFor;

  const ChatThread({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.itemRoom,
    required this.itemCategory,
    required this.itemStatus,
    required this.itemStatusLabel,
    required this.posterId,
    required this.posterName,
    this.posterPhotoUrl,
    required this.seekerId,
    required this.seekerName,
    this.seekerPhotoUrl,
    required this.participants,
    this.lastMessage = '',
    this.lastMessageSenderId = '',
    this.lastMessageAt,
    this.unreadBy = const [],
    this.hiddenFor = const [],
  });

  static String threadIdFor(String itemId, String seekerId) =>
      '${itemId}_$seekerId';

  bool isPoster(String uid) => uid == posterId;

  String otherUserId(String currentUid) =>
      currentUid == posterId ? seekerId : posterId;

  String otherUserName(String currentUid) =>
      currentUid == posterId ? seekerName : posterName;

  String? otherUserPhotoUrl(String currentUid) =>
      currentUid == posterId ? seekerPhotoUrl : posterPhotoUrl;

  bool isUnreadFor(String uid) => unreadBy.contains(uid);

  bool isHiddenFor(String uid) => hiddenFor.contains(uid);

  factory ChatThread.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ChatThread.fromMap(doc.id, doc.data() ?? const {});
  }

  factory ChatThread.fromMap(String id, Map<String, dynamic> data) {
    final status = ItemStatus.fromStorage(data['itemStatus'] as String?);
    final rawStatusLabel = (data['itemStatusLabel'] as String? ?? '').trim();
    final lastAt = data['lastMessageAt'] ?? data['updatedAt'] ?? data['createdAt'];

    return ChatThread(
      id: id,
      itemId: (data['itemId'] ?? '') as String,
      itemName: (data['itemName'] ?? '') as String,
      itemRoom: (data['itemRoom'] ?? '') as String,
      itemCategory: (data['itemCategory'] ?? 'Others') as String,
      itemStatus: status,
      itemStatusLabel:
          rawStatusLabel.isEmpty ? status.defaultLabel : rawStatusLabel,
      posterId: (data['posterId'] ?? '') as String,
      posterName: (data['posterName'] ?? 'Thomasian') as String,
      posterPhotoUrl: data['posterPhotoUrl'] as String?,
      seekerId: (data['seekerId'] ?? '') as String,
      seekerName: (data['seekerName'] ?? 'Thomasian') as String,
      seekerPhotoUrl: data['seekerPhotoUrl'] as String?,
      participants: List<String>.from(
        (data['participants'] as List?) ?? const [],
      ),
      lastMessage: (data['lastMessage'] ?? '') as String,
      lastMessageSenderId: (data['lastMessageSenderId'] ?? '') as String,
      lastMessageAt: lastAt is Timestamp ? lastAt.toDate() : null,
      unreadBy: List<String>.from((data['unreadBy'] as List?) ?? const []),
      hiddenFor: List<String>.from((data['hiddenFor'] as List?) ?? const []),
    );
  }
}

// Individual messages inside `chats/{chatId}/messages/{messageId}`.
class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final String? imageData;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    this.text = '',
    this.imageData,
    this.createdAt,
  });

  factory ChatMessage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ChatMessage.fromMap(doc.id, doc.data() ?? const {});
  }

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    final created = data['createdAt'];
    return ChatMessage(
      id: id,
      senderId: (data['senderId'] ?? '') as String,
      text: (data['text'] ?? '') as String,
      imageData: data['imageData'] as String?,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
