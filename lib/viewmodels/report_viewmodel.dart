import 'package:material_ui/material_ui.dart';

import '../models/found_item.dart';
import '../services/firestore_service.dart';

// ViewModel managing state and submission for the Report a Found Item form.
class ReportViewModel extends ChangeNotifier {
  ReportViewModel({
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.userPhotoUrl,
    this.userPhotoUrlProvider,
    FirestoreService? firestoreService,
    List<LocationRoom>? initialLocations,
  }) : _firestoreService = firestoreService ?? FirestoreService() {
    if (initialLocations != null) {
      _locations = List<LocationRoom>.unmodifiable(initialLocations);
    }
  }

  final String userId;
  final String userName;
  final String userEmail;
  final String? userPhotoUrl;
  final String? Function()? userPhotoUrlProvider;
  final FirestoreService _firestoreService;

  List<LocationRoom> _locations = const [];
  bool _isLoadingLocations = false;
  String? _locationsError;

  String? _selectedCategory;
  DateTime? _selectedDateFound;
  String? _selectedLocation;
  String? _selectedStatusLabel;
  bool _isSubmitting = false;

  List<LocationRoom> get locations => _locations;
  bool get isLoadingLocations => _isLoadingLocations;
  String? get locationsError => _locationsError;
  String? get selectedCategory => _selectedCategory;
  DateTime? get selectedDateFound => _selectedDateFound;
  String? get selectedLocation => _selectedLocation;
  String? get selectedStatusLabel => _selectedStatusLabel;
  bool get isSubmitting => _isSubmitting;

  // Loads selectable CICS rooms from Firestore when not yet fetched.
  Future<void> ensureLocationsLoaded() async {
    if (_locations.isNotEmpty || _isLoadingLocations) return;
    await reloadLocations();
  }

  Future<void> reloadLocations() async {
    if (_isLoadingLocations) return;
    _isLoadingLocations = true;
    _locationsError = null;
    notifyListeners();

    try {
      _locations = await _firestoreService.fetchLocations();
    } catch (e) {
      _locationsError = 'Could not load rooms from Firestore. ($e)';
    } finally {
      _isLoadingLocations = false;
      notifyListeners();
    }
  }

  void setCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setDateFound(DateTime? date) {
    if (_selectedDateFound == date) return;
    _selectedDateFound = date;
    notifyListeners();
  }

  void setLocation(String? location) {
    if (_selectedLocation == location) return;
    _selectedLocation = location;
    notifyListeners();
  }

  void setStatusLabel(String? statusLabel) {
    if (_selectedStatusLabel == statusLabel) return;
    _selectedStatusLabel = statusLabel;
    notifyListeners();
  }

  void resetForm() {
    _selectedCategory = null;
    _selectedDateFound = null;
    _selectedLocation = null;
    _selectedStatusLabel = null;
    notifyListeners();
  }

  Future<bool> submitReport(String itemName) async {
    if (_isSubmitting) return false;
    final trimmedName = itemName.trim();
    if (trimmedName.isEmpty ||
        _selectedCategory == null ||
        _selectedDateFound == null ||
        _selectedLocation == null ||
        _selectedStatusLabel == null ||
        userId.isEmpty) {
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      await _firestoreService.createFoundItem(
        name: trimmedName,
        category: _selectedCategory!,
        dateFound: _selectedDateFound!,
        roomNumber: _selectedLocation!,
        statusLabel: _selectedStatusLabel!,
        posterId: userId,
        posterName: userName,
        posterEmail: userEmail,
        posterPhotoUrl: userPhotoUrlProvider?.call() ?? userPhotoUrl,
      );
      resetForm();
      return true;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
