import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/chat_models.dart';
import '../models/found_item.dart';

// Firestore data access layer for users, found items, claim requests, and post reports.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _firestore.collection('items');

  CollectionReference<Map<String, dynamic>> get _claimsRef =>
      _firestore.collection('claimRequests');

  CollectionReference<Map<String, dynamic>> get _postReportsRef =>
      _firestore.collection('postReports');

  CollectionReference<Map<String, dynamic>> get _locationsRef =>
      _firestore.collection('locations');

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _firestore.collection('chats');

  // Fetches all floors from `locations` and their nested `rooms` subcollections.
  Future<List<LocationRoom>> fetchLocations() async {
    final floorsSnap = await _locationsRef.get();
    final roomFutures = floorsSnap.docs.map((floorDoc) async {
      final floorData = floorDoc.data();
      final floorNo = (floorData['floorNo'] ?? '').toString().trim();
      final roomsSnap = await floorDoc.reference.collection('rooms').get();

      return roomsSnap.docs.map(
        (roomDoc) => LocationRoom.fromFirestore(
          floorDocId: floorDoc.id,
          floorNo: floorNo,
          docId: roomDoc.id,
          data: roomDoc.data(),
        ),
      );
    });

    final perFloorRooms = await Future.wait(roomFutures);
    final allRooms = perFloorRooms.expand((rooms) => rooms).toList();

    allRooms.sort((a, b) {
      final floorA = int.tryParse(a.floorNo) ?? 0;
      final floorB = int.tryParse(b.floorNo) ?? 0;
      if (floorA != floorB) return floorA.compareTo(floorB);
      return a.roomId.toLowerCase().compareTo(b.roomId.toLowerCase());
    });

    return allRooms;
  }

  // Streams the signed-in user's Firestore profile document.
  Stream<AppUser?> watchUserProfile(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    return _usersRef.doc(uid).snapshots().map(
          (doc) => doc.exists ? AppUser.fromFirestore(doc) : null,
        );
  }

  // Backfills the user's Google profile picture when Firestore is missing it.
  Future<void> syncGoogleDefaultPhoto({
    required String uid,
    required String googlePhotoUrl,
    required bool updateActivePhoto,
  }) {
    final trimmed = googlePhotoUrl.trim();
    if (uid.isEmpty || trimmed.isEmpty) return Future.value();
    final updates = <String, dynamic>{
      'uid': uid,
      'googlePhotoUrl': trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (updateActivePhoto) {
      updates['photoUrl'] = trimmed;
    }
    return _usersRef.doc(uid).set(updates, SetOptions(merge: true));
  }

  // Persists editable fields of the user's profile and syncs posterPhotoUrl on existing items.
  Future<void> updateUserProfile({
    required String uid,
    required String phoneNumber,
    required String facebookLink,
    String? photoUrl,
  }) async {
    final updates = <String, dynamic>{
      'uid': uid,
      'phoneNumber': phoneNumber.trim(),
      'facebookLink': facebookLink.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (photoUrl != null) {
      updates['photoUrl'] = photoUrl;
    }
    await _usersRef.doc(uid).set(updates, SetOptions(merge: true));

    if (photoUrl != null) {
      final postedItems =
          await _itemsRef.where('posterId', isEqualTo: uid).get();
      if (postedItems.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (final doc in postedItems.docs) {
          batch.update(doc.reference, {'posterPhotoUrl': photoUrl});
        }
        await batch.commit();
      }
    }
  }

  // Streams how many found items a user has marked or returned.
  Stream<int> watchReturnedCountForUser(String userId) {
    if (userId.isEmpty) return Stream.value(0);
    return _itemsRef.where('posterId', isEqualTo: userId).snapshots().map(
          (snap) => snap.docs
              .where(
                (doc) =>
                    ItemStatus.fromStorage(doc.data()['status'] as String?) ==
                    ItemStatus.returned,
              )
              .length,
        );
  }

  // Persists the user's dark mode and notification preferences.
  Future<void> updateUserSettings({
    required String uid,
    bool? darkMode,
    bool? notificationsEnabled,
  }) {
    final updates = <String, dynamic>{
      'uid': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (darkMode != null) updates['darkMode'] = darkMode;
    if (notificationsEnabled != null) {
      updates['notificationsEnabled'] = notificationsEnabled;
    }
    return _usersRef.doc(uid).set(updates, SetOptions(merge: true));
  }

  // Persists read notification IDs on the signed-in user's profile document.
  Future<void> markNotificationsRead(String uid, Iterable<String> ids) {
    final list = ids.where((id) => id.isNotEmpty).toList(growable: false);
    if (uid.isEmpty || list.isEmpty) return Future.value();
    return _usersRef.doc(uid).set({
      'uid': uid,
      'readNotificationIds': FieldValue.arrayUnion(list),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Streams all found item reports ordered newest-first.
  Stream<List<FoundItem>> watchItems() {
    return _itemsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(FoundItem.fromFirestore).toList(growable: false));
  }

  // Creates a new found item document in Firestore.
  Future<String> createFoundItem({
    required String name,
    required String category,
    required DateTime dateFound,
    required String roomNumber,
    required String statusLabel,
    required String posterId,
    required String posterName,
    required String posterEmail,
    String? posterPhotoUrl,
  }) async {
    final status = ItemStatus.fromReportLabel(statusLabel);
    final docRef = _itemsRef.doc();

    await docRef.set({
      'name': name.trim(),
      'category': category.trim(),
      'roomNumber': roomNumber.trim(),
      'dateFound': Timestamp.fromDate(dateFound),
      'status': status.storageKey,
      'statusLabel': statusLabel.trim(),
      'posterId': posterId,
      'posterName': posterName.trim(),
      'posterEmail': posterEmail.trim(),
      'posterPhotoUrl': posterPhotoUrl,
      'claimRequestCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // Streams claim requests submitted for items posted by [posterId].
  Stream<List<ClaimRequest>> watchClaimsForPoster(String posterId) {
    if (posterId.isEmpty) return Stream.value(const []);
    return _claimsRef
        .where('posterId', isEqualTo: posterId)
        .snapshots()
        .map(_sortClaimsDescending);
  }

  // Streams claim requests submitted by [claimantId].
  Stream<List<ClaimRequest>> watchClaimsByClaimant(String claimantId) {
    if (claimantId.isEmpty) return Stream.value(const []);
    return _claimsRef
        .where('claimantId', isEqualTo: claimantId)
        .snapshots()
        .map(_sortClaimsDescending);
  }

  List<ClaimRequest> _sortClaimsDescending(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final claims = snap.docs.map(ClaimRequest.fromFirestore).toList();
    claims.sort((a, b) {
      final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
      final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
      return bTime.compareTo(aTime);
    });
    return claims;
  }

  // Submits a claim request using a deterministic ID per `(itemId, claimantId)`
  // makes it so duplicate pending requests from double-taps cannot be created.
  Future<void> submitClaimRequest({
    required FoundItem item,
    required String claimantId,
    required String claimantName,
    required String claimantEmail,
    String? claimantPhotoUrl,
    required String contactInfo,
    String? verificationDescription,
    String? proofImageData,
  }) async {
    final claimDocId = '${item.id}_$claimantId';
    final claimRef = _claimsRef.doc(claimDocId);
    final itemRef = _itemsRef.doc(item.id);

    await _firestore.runTransaction((tx) async {
      // Execute all Firestore transaction reads before any writes.
      final itemSnap = await tx.get(itemRef);
      final claimSnap = await tx.get(claimRef);

      if (!itemSnap.exists) {
        throw StateError('This item report is no longer available.');
      }

      final currentItemStatus = ItemStatus.fromStorage(
        itemSnap.data()?['status'] as String?,
      );
      if (currentItemStatus == ItemStatus.returned) {
        throw StateError('This item has already been marked as returned.');
      }

      if (claimSnap.exists) {
        final existingStatus = ClaimStatus.fromStorage(
          claimSnap.data()?['status'] as String?,
        );
        if (existingStatus == ClaimStatus.pending) {
          throw StateError(
            'You already have a pending claim request for this item.',
          );
        }
        if (existingStatus == ClaimStatus.approved) {
          throw StateError(
            'Your claim for this item has already been approved.',
          );
        }
      }

      tx.set(claimRef, {
        'itemId': item.id,
        'itemName': item.name,
        'itemRoom': item.roomNumber,
        'itemCategory': item.category,
        'itemStatus': item.status.storageKey,
        'itemStatusLabel': item.statusLabel,
        'posterId': item.posterId,
        'posterName': item.posterName,
        'claimantId': claimantId,
        'claimantName': claimantName.trim(),
        'claimantEmail': claimantEmail.trim(),
        'claimantPhotoUrl': claimantPhotoUrl,
        'contactInfo': contactInfo.trim(),
        'verificationDescription': verificationDescription?.trim(),
        'proofImageData': proofImageData,
        'status': ClaimStatus.pending.storageKey,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.update(itemRef, {
        'claimRequestCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Approves or rejects a pending claim request. Approving marks the item Returned.
  Future<void> reviewClaimRequest({
    required ClaimRequest claim,
    required bool approve,
    String? rejectionReason,
  }) async {
    final claimRef = _claimsRef.doc(claim.id);
    final itemRef = _itemsRef.doc(claim.itemId);

    await _firestore.runTransaction((tx) async {
      // Execute all Firestore transaction reads before any writes.
      final claimSnap = await tx.get(claimRef);
      final itemSnap = await tx.get(itemRef);

      if (!claimSnap.exists) {
        throw StateError('Claim request no longer exists.');
      }
      final currentClaimStatus = ClaimStatus.fromStorage(
        claimSnap.data()?['status'] as String?,
      );
      if (currentClaimStatus != ClaimStatus.pending) {
        throw StateError('This claim request has already been processed.');
      }

      final claimUpdates = <String, dynamic>{
        'status': approve
            ? ClaimStatus.approved.storageKey
            : ClaimStatus.rejected.storageKey,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (!approve && rejectionReason != null && rejectionReason.trim().isNotEmpty) {
        claimUpdates['rejectionReason'] = rejectionReason.trim();
      }
      tx.update(claimRef, claimUpdates);

      if (itemSnap.exists) {
        final currentCount =
            (itemSnap.data()?['claimRequestCount'] as num?)?.toInt() ?? 0;
        final nextCount = (currentCount - 1).clamp(0, 999);
        final itemUpdates = <String, dynamic>{
          'claimRequestCount': nextCount,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (approve) {
          itemUpdates['status'] = ItemStatus.returned.storageKey;
          itemUpdates['statusLabel'] = ItemStatus.returned.defaultLabel;
          itemUpdates['returnedAt'] = FieldValue.serverTimestamp();
        }
        tx.update(itemRef, itemUpdates);
      }
    });
  }

  // Updates an item report's status and display label.
  Future<void> updateItemStatus({
    required String itemId,
    required ItemStatus status,
    required String statusLabel,
  }) {
    final updates = <String, dynamic>{
      'status': status.storageKey,
      'statusLabel': statusLabel,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (status == ItemStatus.returned) {
      updates['returnedAt'] = FieldValue.serverTimestamp();
    } else {
      updates['isArchived'] = false;
      updates['returnedAt'] = null;
      updates['archivedAt'] = null;
    }
    return _itemsRef.doc(itemId).update(updates);
  }

  // Marks an item report as Returned directly by the original poster.
  Future<void> markItemAsReturned(String itemId) {
    return updateItemStatus(
      itemId: itemId,
      status: ItemStatus.returned,
      statusLabel: ItemStatus.returned.defaultLabel,
    );
  }

  // Archives or restores a completed item report.
  Future<void> archiveFoundItem(String itemId, {bool archived = true}) {
    return _itemsRef.doc(itemId).update({
      'isArchived': archived,
      'archivedAt': archived ? FieldValue.serverTimestamp() : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Archives or restores a non-pending claim request.
  Future<void> archiveClaimRequest(String claimId, {bool archived = true}) {
    return _claimsRef.doc(claimId).update({
      'isArchived': archived,
      'archivedAt': archived ? FieldValue.serverTimestamp() : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Streams all chats that include [userId], ordered newest-activity-first.
  Stream<List<ChatThread>> watchChatsForUser(String userId) {
    if (userId.isEmpty) return Stream.value(const []);
    return _chatsRef
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snap) {
      final threads = snap.docs.map(ChatThread.fromFirestore).toList();
      threads.sort((a, b) {
        final aTime = a.lastMessageAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.lastMessageAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
      return threads;
    });
  }

  // Streams a single item report by ID for live status in chat rooms.
  Stream<FoundItem?> watchItem(String itemId) {
    if (itemId.isEmpty) return Stream.value(null);
    return _itemsRef.doc(itemId).snapshots().map(
          (doc) => doc.exists ? FoundItem.fromFirestore(doc) : null,
        );
  }

  // Streams a specific claim request by `(itemId, seekerId)` if one exists.
  Stream<ClaimRequest?> watchClaimForSeeker({
    required String itemId,
    required String seekerId,
  }) {
    if (itemId.isEmpty || seekerId.isEmpty) return Stream.value(null);
    return _claimsRef.doc('${itemId}_$seekerId').snapshots().map(
          (doc) => doc.exists ? ClaimRequest.fromFirestore(doc) : null,
        );
  }

  // Opens an existing report-linked chat or creates it deterministically.
  Future<ChatThread> openOrCreateChat({
    required String itemId,
    required String itemName,
    required String itemRoom,
    required String itemCategory,
    required ItemStatus itemStatus,
    required String itemStatusLabel,
    required String posterId,
    required String posterName,
    String? posterPhotoUrl,
    required String seekerId,
    required String seekerName,
    String? seekerPhotoUrl,
    String? viewerUserId,
  }) async {
    final chatId = ChatThread.threadIdFor(itemId, seekerId);
    final docRef = _chatsRef.doc(chatId);
    final snap = await docRef.get();

    if (!snap.exists) {
      await docRef.set({
        'itemId': itemId,
        'itemName': itemName.trim(),
        'itemRoom': itemRoom.trim(),
        'itemCategory': itemCategory.trim(),
        'itemStatus': itemStatus.storageKey,
        'itemStatusLabel': itemStatusLabel.trim(),
        'posterId': posterId,
        'posterName': posterName.trim(),
        'posterPhotoUrl': posterPhotoUrl,
        'seekerId': seekerId,
        'seekerName': seekerName.trim(),
        'seekerPhotoUrl': seekerPhotoUrl,
        'participants': [posterId, seekerId],
        'lastMessage': '',
        'lastMessageSenderId': '',
        'unreadBy': <String>[],
        'hiddenFor': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
      final created = await docRef.get();
      return ChatThread.fromFirestore(created);
    }

    final existing = ChatThread.fromFirestore(snap);
    final unhideId = viewerUserId ?? '';
    if (unhideId.isNotEmpty && existing.isHiddenFor(unhideId)) {
      await docRef.update({
        'hiddenFor': FieldValue.arrayRemove([unhideId]),
      });
      final fresh = await docRef.get();
      return ChatThread.fromFirestore(fresh);
    }

    return existing;
  }

  // Streams messages inside a report-linked chat ordered oldest-to-newest.
  Stream<List<ChatMessage>> watchMessages(String chatId) {
    if (chatId.isEmpty) return Stream.value(const []);
    return _chatsRef
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(ChatMessage.fromFirestore)
              .toList(growable: false),
        );
  }

  // Sends a text or image message and updates the parent thread summary.
  Future<void> sendMessage({
    required ChatThread thread,
    required String senderId,
    String text = '',
    String? imageData,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && (imageData == null || imageData.isEmpty)) return;

    final chatRef = _chatsRef.doc(thread.id);
    final messageRef = chatRef.collection('messages').doc();
    final recipientId = thread.otherUserId(senderId);

    final batch = _firestore.batch();
    batch.set(messageRef, {
      'senderId': senderId,
      'text': trimmed,
      'imageData': imageData,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(chatRef, {
      'lastMessage': trimmed.isNotEmpty ? trimmed : 'Sent a photo',
      'lastMessageSenderId': senderId,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'unreadBy': FieldValue.arrayUnion([recipientId]),
      'hiddenFor': <String>[],
    });
    await batch.commit();
  }

  // Marks all messages in [chatId] as read by [userId].
  Future<void> markChatRead(String chatId, String userId) {
    if (chatId.isEmpty || userId.isEmpty) return Future.value();
    return _chatsRef.doc(chatId).update({
      'unreadBy': FieldValue.arrayRemove([userId]),
    });
  }

  // Hides a chat conversation only for [userId]; a new message unhides it again.
  Future<void> deleteChatForUser(String chatId, String userId) {
    if (chatId.isEmpty || userId.isEmpty) return Future.value();
    return _chatsRef.doc(chatId).update({
      'hiddenFor': FieldValue.arrayUnion([userId]),
      'unreadBy': FieldValue.arrayRemove([userId]),
    });
  }

  // Deletes an item report owned by the current poster.
  Future<void> deleteFoundItem(String itemId) {
    return _itemsRef.doc(itemId).delete();
  }

  // Submits a moderation flag report directly to Firestore for admin review.
  Future<void> reportPost({
    required String itemId,
    required String itemName,
    String itemCategory = '',
    String itemRoom = '',
    String posterId = '',
    String posterName = '',
    String posterEmail = '',
    required String reporterId,
    String reporterName = '',
    required String reporterEmail,
    required String reason,
  }) {
    return _postReportsRef.add({
      'itemId': itemId,
      'itemName': itemName,
      'itemCategory': itemCategory.trim(),
      'itemRoom': itemRoom.trim(),
      'posterId': posterId,
      'posterName': posterName.trim(),
      'posterEmail': posterEmail.trim(),
      'reporterId': reporterId,
      'reporterName': reporterName.trim(),
      'reporterEmail': reporterEmail.trim(),
      'reason': reason.trim(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
