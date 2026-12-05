import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/found_item.dart';
import '../services/firestore_service.dart';

// ViewModel managing the signed-in user's reported items, incoming claim
// requests, and claims submitted by the user on others' items.
class MyReportsViewModel extends ChangeNotifier {
  MyReportsViewModel({
    required this.currentUserId,
    FirestoreService? firestoreService,
    List<FoundItem>? initialItems,
    List<ClaimRequest>? initialIncomingClaims,
    List<ClaimRequest>? initialSubmittedClaims,
  }) : _firestoreService = firestoreService ?? FirestoreService() {
    if (initialItems != null ||
        initialIncomingClaims != null ||
        initialSubmittedClaims != null) {
      _allMyItems = (initialItems ?? const [])
          .where((item) => item.posterId == currentUserId)
          .toList(growable: false);
      _incomingClaims =
          List<ClaimRequest>.unmodifiable(initialIncomingClaims ?? const []);
      _submittedClaims =
          List<ClaimRequest>.unmodifiable(initialSubmittedClaims ?? const []);
      _isLoading = false;
      return;
    }

    _itemsSub = _firestoreService.watchItems().listen(
      (items) {
        _allMyItems = items
            .where((item) => item.posterId == currentUserId)
            .toList(growable: false);
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load your reports. ($error)';
        notifyListeners();
      },
    );

    if (currentUserId.isNotEmpty) {
      _incomingSub = _firestoreService.watchClaimsForPoster(currentUserId).listen(
        (claims) {
          _incomingClaims = claims;
          notifyListeners();
        },
        onError: (_) {},
      );
      _submittedSub =
          _firestoreService.watchClaimsByClaimant(currentUserId).listen(
        (claims) {
          _submittedClaims = claims;
          notifyListeners();
        },
        onError: (_) {},
      );
    }
  }

  final String currentUserId;
  final FirestoreService _firestoreService;

  StreamSubscription<List<FoundItem>>? _itemsSub;
  StreamSubscription<List<ClaimRequest>>? _incomingSub;
  StreamSubscription<List<ClaimRequest>>? _submittedSub;

  List<FoundItem> _allMyItems = const [];
  List<ClaimRequest> _incomingClaims = const [];
  List<ClaimRequest> _submittedClaims = const [];

  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ItemStatus? _selectedStatus;
  bool _activeExpanded = true;
  bool _completedExpanded = true;
  bool _submittedClaimsExpanded = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ItemStatus? get selectedStatus => _selectedStatus;
  bool get activeExpanded => _activeExpanded;
  bool get completedExpanded => _completedExpanded;
  bool get submittedClaimsExpanded => _submittedClaimsExpanded;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _selectedStatus != null;

  int get totalPendingIncomingClaims =>
      _incomingClaims.where((c) => c.status == ClaimStatus.pending).length;

  List<FoundItem> get _filteredMyItems {
    final q = _searchQuery.trim().toLowerCase();
    return _allMyItems.where((item) {
      if (_selectedCategory != 'All' &&
          item.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_selectedStatus != null && item.status != _selectedStatus) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${item.name} ${item.category} ${item.roomNumber} ${item.statusLabel}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList(growable: false);
  }

  List<FoundItem> get activeReports => _filteredMyItems
      .where((item) => item.status != ItemStatus.returned)
      .toList(growable: false);

  List<FoundItem> get completedReports => _filteredMyItems
      .where((item) => item.status == ItemStatus.returned)
      .toList(growable: false);

  List<ClaimRequest> get submittedClaims {
    final q = _searchQuery.trim().toLowerCase();
    return _submittedClaims.where((claim) {
      if (q.isEmpty) return true;
      final haystack =
          '${claim.itemName} ${claim.itemRoom} ${claim.status.label}'
              .toLowerCase();
      return haystack.contains(q);
    }).toList(growable: false);
  }

  int pendingClaimCountForItem(String itemId) {
    return _incomingClaims
        .where((c) => c.itemId == itemId && c.status == ClaimStatus.pending)
        .length;
  }

  List<ClaimRequest> claimsForItem(String itemId) {
    final list = _incomingClaims
        .where((c) => c.itemId == itemId)
        .toList();
    list.sort((a, b) {
      if (a.status != b.status) {
        if (a.status == ClaimStatus.pending) return -1;
        if (b.status == ClaimStatus.pending) return 1;
      }
      final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
      final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
      return bTime.compareTo(aTime);
    });
    return list;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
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

  void toggleActiveExpanded() {
    _activeExpanded = !_activeExpanded;
    notifyListeners();
  }

  void toggleCompletedExpanded() {
    _completedExpanded = !_completedExpanded;
    notifyListeners();
  }

  void toggleSubmittedClaimsExpanded() {
    _submittedClaimsExpanded = !_submittedClaimsExpanded;
    notifyListeners();
  }

  FoundItem? findItemById(String itemId) {
    for (final item in _allMyItems) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  Future<void> reviewClaim({
    required ClaimRequest claim,
    required bool approve,
    String? rejectionReason,
  }) {
    return _firestoreService.reviewClaimRequest(
      claim: claim,
      approve: approve,
      rejectionReason: rejectionReason,
    );
  }

  Future<void> updateItemStatus({
    required String itemId,
    required ItemStatus status,
    required String statusLabel,
  }) {
    return _firestoreService.updateItemStatus(
      itemId: itemId,
      status: status,
      statusLabel: statusLabel,
    );
  }

  Future<void> markAsReturned(String itemId) {
    return _firestoreService.markItemAsReturned(itemId);
  }

  Future<void> deleteReport(String itemId) {
    return _firestoreService.deleteFoundItem(itemId);
  }

  @override
  void dispose() {
    _itemsSub?.cancel();
    _incomingSub?.cancel();
    _submittedSub?.cancel();
    super.dispose();
  }
}
