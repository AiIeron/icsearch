import 'package:material_ui/material_ui.dart';

import '../models/found_item.dart';

/// Category chip metadata rendered in the Home horizontal filter strip.
class HomeCategoryChip {
  final String label;
  final Color color;

  const HomeCategoryChip({
    required this.label,
    required this.color,
  });
}

/// ViewModel managing the Home page recent finds, search query, and filters.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    List<FoundItem>? initialItems,
    int? unreadNotifications,
  })  : _allItems = List<FoundItem>.unmodifiable(
          initialItems ?? FoundItem.sampleFinds,
        ),
        _unreadNotifications = unreadNotifications ?? 3;

  static const List<HomeCategoryChip> categoryChips = [
    HomeCategoryChip(label: 'All', color: Color(0xFFF06A6A)),
    HomeCategoryChip(label: 'Gadgets', color: Color(0xFFF5935A)),
    HomeCategoryChip(label: 'Wallets', color: Color(0xFFF7D55E)),
    HomeCategoryChip(label: 'IDs', color: Color(0xFF9BE564)),
    HomeCategoryChip(label: 'Bottles', color: Color(0xFF66B3FF)),
    HomeCategoryChip(label: 'Keys', color: Color(0xFFF266E3)),
    HomeCategoryChip(label: 'Supplies', color: Color(0xFFEE7474)),
  ];

  final List<FoundItem> _allItems;
  int _unreadNotifications;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ItemStatus? _selectedStatus;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ItemStatus? get selectedStatus => _selectedStatus;
  int get unreadNotifications => _unreadNotifications;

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
}
