import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/chat_models.dart';
import '../models/found_item.dart';
import '../services/firestore_service.dart';

// Filter options for the Chats list screen to help user understand which is which.
enum ChatFilter {
  all('All'),
  claiming('Claiming'),
  activity('Activity'),
  unread('Unread');

  final String label;
  const ChatFilter(this.label);
}

// ViewModel managing the signed-in user's report-linked conversations.
class ChatsViewModel extends ChangeNotifier {
  ChatsViewModel({
    required this.currentUserId,
    FirestoreService? firestoreService,
    List<ChatThread>? initialThreads,
  }) : _firestoreService = initialThreads != null
            ? firestoreService
            : (firestoreService ?? FirestoreService()) {
    if (initialThreads != null) {
      _threads = List<ChatThread>.unmodifiable(initialThreads);
      _isLoading = false;
      return;
    }

    if (currentUserId.isEmpty) {
      _isLoading = false;
      return;
    }

    _sub = _firestoreService!.watchChatsForUser(currentUserId).listen(
      (threads) {
        _threads = threads;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load chats. ($error)';
        notifyListeners();
      },
    );
  }

  final String currentUserId;
  final FirestoreService? _firestoreService;
  StreamSubscription<List<ChatThread>>? _sub;

  List<ChatThread> _threads = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  ChatFilter _filter = ChatFilter.all;

  List<ChatThread> get allThreads => _threads
      .where((thread) => !thread.isHiddenFor(currentUserId))
      .toList(growable: false);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  ChatFilter get filter => _filter;
  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _filter != ChatFilter.all;

  List<ChatThread> get filteredThreads {
    final q = _searchQuery.trim().toLowerCase();
    return _threads.where((thread) {
      if (thread.isHiddenFor(currentUserId)) return false;
      switch (_filter) {
        case ChatFilter.claiming:
          if (thread.seekerId != currentUserId) return false;
        case ChatFilter.activity:
          if (thread.posterId != currentUserId) return false;
        case ChatFilter.unread:
          if (!thread.isUnreadFor(currentUserId)) return false;
        case ChatFilter.all:
          break;
      }

      if (q.isNotEmpty) {
        final other = thread.otherUserName(currentUserId);
        final haystack =
            '$other ${thread.itemName} ${thread.itemRoom} ${thread.lastMessage}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList(growable: false);
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(ChatFilter next) {
    if (_filter == next) return;
    _filter = next;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _filter = ChatFilter.all;
    notifyListeners();
  }

  Future<ChatThread> openOrCreateForItem({
    required FoundItem item,
    required String seekerId,
    required String seekerName,
    String? seekerPhotoUrl,
  }) {
    return (_firestoreService ?? FirestoreService()).openOrCreateChat(
      itemId: item.id,
      itemName: item.name,
      itemRoom: item.roomNumber,
      itemCategory: item.category,
      itemStatus: item.status,
      itemStatusLabel: item.statusLabel,
      posterId: item.posterId,
      posterName: item.posterName,
      posterPhotoUrl: item.posterPhotoUrl,
      seekerId: seekerId,
      seekerName: seekerName,
      seekerPhotoUrl: seekerPhotoUrl,
      viewerUserId: currentUserId,
    );
  }

  Future<ChatThread> openOrCreateForClaim({
    required ClaimRequest claim,
    String? posterPhotoUrl,
  }) {
    return (_firestoreService ?? FirestoreService()).openOrCreateChat(
      itemId: claim.itemId,
      itemName: claim.itemName,
      itemRoom: claim.itemRoom,
      itemCategory: claim.itemCategory,
      itemStatus: claim.itemStatus,
      itemStatusLabel: claim.itemStatusLabel,
      posterId: claim.posterId,
      posterName: claim.posterName,
      posterPhotoUrl: posterPhotoUrl,
      seekerId: claim.claimantId,
      seekerName: claim.claimantName,
      seekerPhotoUrl: claim.claimantPhotoUrl,
      viewerUserId: currentUserId,
    );
  }

  Future<void> deleteChat(String chatId) async {
    await (_firestoreService ?? FirestoreService()).deleteChatForUser(
      chatId,
      currentUserId,
    );
    _threads = _threads
        .map(
          (thread) => thread.id == chatId
              ? ChatThread(
                  id: thread.id,
                  itemId: thread.itemId,
                  itemName: thread.itemName,
                  itemRoom: thread.itemRoom,
                  itemCategory: thread.itemCategory,
                  itemStatus: thread.itemStatus,
                  itemStatusLabel: thread.itemStatusLabel,
                  posterId: thread.posterId,
                  posterName: thread.posterName,
                  posterPhotoUrl: thread.posterPhotoUrl,
                  seekerId: thread.seekerId,
                  seekerName: thread.seekerName,
                  seekerPhotoUrl: thread.seekerPhotoUrl,
                  participants: thread.participants,
                  lastMessage: thread.lastMessage,
                  lastMessageSenderId: thread.lastMessageSenderId,
                  lastMessageAt: thread.lastMessageAt,
                  unreadBy: thread.unreadBy
                      .where((uid) => uid != currentUserId)
                      .toList(growable: false),
                  hiddenFor: {...thread.hiddenFor, currentUserId}.toList(),
                )
              : thread,
        )
        .toList(growable: false);
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
