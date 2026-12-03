import 'dart:async';

import 'package:material_ui/material_ui.dart';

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
// filters, and pending claim alert count.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    String currentUserId = '',
    FirestoreService? firestoreService,
    List<FoundItem>? initialItems,
    int? unreadNotifications,
  }) : _unreadNotifications = unreadNotifications ?? 0 {
    if (initialItems != null) {
      _allItems = List<FoundItem>.unmodifiable(initialItems);
      _isLoading = false;
      return;
    }

    final service = firestoreService ?? FirestoreService();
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
          final pendingCount =
              claims.where((c) => c.status == ClaimStatus.pending).length;
          _unreadNotifications = pendingCount;
          notifyListeners();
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

  StreamSubscription<List<FoundItem>>? _itemsSub;
  StreamSubscription<List<ClaimRequest>>? _claimsSub;

  List<FoundItem> _allItems = const [];
  bool _isLoading = true;
  String? _errorMessage;
  int _unreadNotifications;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ItemStatus? _selectedStatus;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ItemStatus? get selectedStatus => _selectedStatus;
  int get unreadNotifications => _unreadNotifications;
  bool get hasAnyItems => _allItems.isNotEmpty;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _selectedStatus != null;

  List<FoundItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _allItems.where((item) {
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

  void markNotificationsRead() {
    if (_unreadNotifications == 0) return;
    _unreadNotifications = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _itemsSub?.cancel();
    _claimsSub?.cancel();
    super.dispose();
  }
}
