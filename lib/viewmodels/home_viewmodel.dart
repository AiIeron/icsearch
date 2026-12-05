import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/chat_models.dart';
import '../models/found_item.dart';
import '../services/firestore_service.dart';

// Category chip metadata rendered in the Home horizontal filter strip.
class HomeCategoryChip {
  final String label;
  final Color color;

  const HomeCategoryChip({
    required this.label,
    required this.color,
  });
}

// ViewModel managing the Home page recent finds from Firestore, search query,
// filters, and notifications, only new messages and claim requests.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    this.currentUserId = '',
    FirestoreService? firestoreService,
    List<FoundItem>? initialItems,
    List<AppNotification>? initialNotifications,
  }) : _firestoreService = initialItems != null
            ? firestoreService
            : (firestoreService ?? FirestoreService()) {
    if (initialNotifications != null) {
      for (final item in initialNotifications) {
        if (item.type == NotificationType.newMessage) {
          _messageNotifications = [..._messageNotifications, item];
        } else if (item.type == NotificationType.newClaimRequest) {
          _extraClaimNotifications = [..._extraClaimNotifications, item];
        }
      }
    }

    if (initialItems != null) {
      _allItems = List<FoundItem>.unmodifiable(initialItems);
      _isLoading = false;
      return;
    }

    final service = _firestoreService!;
    _itemsSub = service.watchItems().listen(
      (items) {
        _allItems = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load reported items. ($error)';
        notifyListeners();
      },
    );

    if (currentUserId.isNotEmpty) {
      _claimsSub = service.watchClaimsForPoster(currentUserId).listen(
        (claims) {
          _pendingClaims = claims
              .where((c) => c.status == ClaimStatus.pending)
              .toList(growable: false);
          notifyListeners();
        },
        onError: (_) {},
      );
      _chatsSub = service.watchChatsForUser(currentUserId).listen(
        (threads) {
          final msgAlerts = <AppNotification>[
            for (final ChatThread thread in threads)
              if (thread.isUnreadFor(currentUserId) &&
                  thread.lastMessage.trim().isNotEmpty)
                AppNotification(
                  id: 'chat_${thread.id}_${thread.lastMessageAt?.millisecondsSinceEpoch ?? 0}',
                  type: NotificationType.newMessage,
                  title: 'New message from ${thread.otherUserName(currentUserId)}',
                  subtitle: '${thread.itemName} • ${thread.lastMessage}',
                  itemId: thread.itemId,
                  createdAt: thread.lastMessageAt,
                ),
          ];
          updateMessageNotifications(msgAlerts);
        },
        onError: (_) {},
      );
    }
  }

  static const List<HomeCategoryChip> categoryChips = [
    HomeCategoryChip(label: 'All', color: Color(0xFFF06A6A)),
    HomeCategoryChip(label: 'Laptops', color: Color(0xFFF5935A)),
    HomeCategoryChip(label: 'Tablets', color: Color(0xFFF7D55E)),
    HomeCategoryChip(label: 'Phones', color: Color(0xFF9BE564)),
    HomeCategoryChip(label: 'Wallets', color: Color(0xFF66B3FF)),
    HomeCategoryChip(label: 'IDs', color: Color(0xFFF266E3)),
    HomeCategoryChip(label: 'Keys', color: Color(0xFFEE7474)),
    HomeCategoryChip(label: 'Headphones', color: Color(0xFF7AD7C0)),
    HomeCategoryChip(label: 'Peripherals', color: Color(0xFFFFB26B)),
    HomeCategoryChip(label: 'Tumblers', color: Color(0xFF8EC5FC)),
    HomeCategoryChip(label: 'Bags', color: Color(0xFFC5A3FF)),
    HomeCategoryChip(label: 'Clothing', color: Color(0xFFF79AD3)),
    HomeCategoryChip(label: 'Others', color: Color(0xFFBDBDBD)),
  ];

  final String currentUserId;
  final FirestoreService? _firestoreService;
  StreamSubscription<List<FoundItem>>? _itemsSub;
  StreamSubscription<List<ClaimRequest>>? _claimsSub;
  StreamSubscription<List<ChatThread>>? _chatsSub;

  List<FoundItem> _allItems = const [];
  List<ClaimRequest> _pendingClaims = const [];
  List<AppNotification> _messageNotifications = const [];
  List<AppNotification> _extraClaimNotifications = const [];
  final Set<String> _readNotificationIds = {};

  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ItemStatus? _selectedStatus;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ItemStatus? get selectedStatus => _selectedStatus;
  bool get hasAnyItems => _allItems.isNotEmpty;

  // Normalizes a room label such as "Room 1701" or "1701" to a comparable key.
  static String normalizeRoomKey(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.startsWith('room ')) {
      return trimmed.substring(5).trim();
    }
    return trimmed;
  }

  // Returns non-returned found items matching any of [roomAliases].
  List<FoundItem> itemsForRoom(Iterable<String> roomAliases) {
    final keys = roomAliases
        .map(normalizeRoomKey)
        .where((k) => k.isNotEmpty)
        .toSet();
    if (keys.isEmpty) return const [];
    return _allItems
        .where(
          (item) =>
              item.status != ItemStatus.returned &&
              keys.contains(normalizeRoomKey(item.roomNumber)),
        )
        .toList(growable: false);
  }

  // Stores and returns only new messages and new claim requests on reports.
  List<AppNotification> get notifications {
    final items = <AppNotification>[
      for (final msg in _messageNotifications)
        if (msg.type == NotificationType.newMessage)
          AppNotification(
            id: msg.id,
            type: msg.type,
            title: msg.title,
            subtitle: msg.subtitle,
            itemId: msg.itemId,
            createdAt: msg.createdAt,
            isRead: msg.isRead || _readNotificationIds.contains(msg.id),
          ),
      for (final extra in _extraClaimNotifications)
        if (extra.type == NotificationType.newClaimRequest)
          AppNotification(
            id: extra.id,
            type: extra.type,
            title: extra.title,
            subtitle: extra.subtitle,
            itemId: extra.itemId,
            createdAt: extra.createdAt,
            isRead: extra.isRead || _readNotificationIds.contains(extra.id),
          ),
      for (final claim in _pendingClaims)
        AppNotification.fromClaimRequest(
          claim,
          isRead: _readNotificationIds.contains('claim_${claim.id}'),
        ),
    ];
    items.sort((a, b) {
      final aMs = a.createdAt?.millisecondsSinceEpoch ?? 0;
      final bMs = b.createdAt?.millisecondsSinceEpoch ?? 0;
      return bMs.compareTo(aMs);
    });
    return List<AppNotification>.unmodifiable(items);
  }

  int get unreadNotifications =>
      notifications.where((n) => !n.isRead).length;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _selectedStatus != null;

  List<FoundItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _allItems.where((item) {
      if (item.isArchivedOrExpired) return false;
      if (_selectedCategory != 'All' &&
          item.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_selectedStatus != null && item.status != _selectedStatus) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${item.name} ${item.category} ${item.roomNumber} ${item.statusLabel}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList(growable: false);
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(String category) {
    final next = _selectedCategory == category ? 'All' : category;
    if (_selectedCategory == next) return;
    _selectedCategory = next;
    notifyListeners();
  }

  void selectStatus(ItemStatus? status) {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedStatus = null;
    notifyListeners();
  }

  void syncReadNotificationIds(Iterable<String> ids) {
    final before = _readNotificationIds.length;
    _readNotificationIds.addAll(ids);
    if (_readNotificationIds.length != before) {
      notifyListeners();
    }
  }

  // Accepts only newMessage notifications; all other types are ignored.
  void updateMessageNotifications(List<AppNotification> messages) {
    _messageNotifications = messages
        .where((n) => n.type == NotificationType.newMessage)
        .toList(growable: false);
    notifyListeners();
  }

  void markNotificationRead(String id) {
    if (id.isEmpty || _readNotificationIds.contains(id)) return;
    _readNotificationIds.add(id);
    notifyListeners();
    if (currentUserId.isNotEmpty && _firestoreService != null) {
      _firestoreService
          .markNotificationsRead(currentUserId, [id])
          .catchError((_) {});
    }
  }

  void markNotificationsRead() {
    final unreadIds = notifications
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList(growable: false);
    if (unreadIds.isEmpty) return;
    _readNotificationIds.addAll(unreadIds);
    notifyListeners();
    if (currentUserId.isNotEmpty && _firestoreService != null) {
      _firestoreService
          .markNotificationsRead(currentUserId, unreadIds)
          .catchError((_) {});
    }
  }

  @override
  void dispose() {
    _itemsSub?.cancel();
    _claimsSub?.cancel();
    _chatsSub?.cancel();
    super.dispose();
  }
}
