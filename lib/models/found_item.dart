import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

// Availability statuses / custody status of a reported found item.
enum ItemStatus {
  onHand('On hand'),
  techBooth('Tech Booth'),
  returned('Returned');

  final String defaultLabel;
  const ItemStatus(this.defaultLabel);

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

/// Model representing a found item card displayed on the Home directory.
class FoundItem {
  final String id;
  final String name;
  final String category;
  final String roomNumber;
  final String statusLabel;
  final ItemStatus status;
  final String? imageUrl;
  final IconData placeholderIcon;

  const FoundItem({
    required this.id,
    required this.name,
    required this.category,
    required this.roomNumber,
    required this.statusLabel,
    required this.status,
    this.imageUrl,
    this.placeholderIcon = Icons.inventory_2_outlined,
  });

  /// Sample found items for now, paimplement nalang yung database connection!
  static const List<FoundItem> sampleFinds = [
    FoundItem(
      id: 'item-1',
      name: 'Black Wallet',
      category: 'Wallets',
      roomNumber: 'Room 1903',
      statusLabel: 'Returned',
      status: ItemStatus.returned,
      placeholderIcon: Icons.account_balance_wallet_outlined,
    ),
    FoundItem(
      id: 'item-2',
      name: 'AirPods Case',
      category: 'Gadgets',
      roomNumber: 'Room 1911',
      statusLabel: '19th Floor Tech Booth',
      status: ItemStatus.techBooth,
      placeholderIcon: Icons.headphones_outlined,
    ),
    FoundItem(
      id: 'item-3',
      name: 'Aquaflask 32oz',
      category: 'Bottles',
      roomNumber: 'Room 1805',
      statusLabel: 'On hand',
      status: ItemStatus.onHand,
      placeholderIcon: Icons.local_drink_outlined,
    ),
    FoundItem(
      id: 'item-4',
      name: 'UST Student ID',
      category: 'IDs',
      roomNumber: 'Room 1802',
      statusLabel: '18th Floor Tech Booth',
      status: ItemStatus.techBooth,
      placeholderIcon: Icons.badge_outlined,
    ),
    FoundItem(
      id: 'item-5',
      name: 'Casio Calculator',
      category: 'Supplies',
      roomNumber: 'Room 1907',
      statusLabel: 'On hand',
      status: ItemStatus.onHand,
      placeholderIcon: Icons.calculate_outlined,
    ),
    FoundItem(
      id: 'item-6',
      name: 'Dorm Keychain',
      category: 'Keys',
      roomNumber: 'Room 1810',
      statusLabel: 'Returned',
      status: ItemStatus.returned,
      placeholderIcon: Icons.vpn_key_outlined,
    ),
  ];
}
