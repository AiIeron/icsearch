import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_widgets.dart';
import '../../models/found_item.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../items/item_details_sheet.dart';

const double _kMapWidth = 339.36;
const double _kMapHeight = 416.64;

const List<String> _kFloors = ['17', '18', '19', '20'];

class _MapRoomSpot {
  final String id;
  final String displayTitle;
  final String subtitle;
  final List<String> aliases;
  final Rect rect;

  const _MapRoomSpot({
    required this.id,
    required this.displayTitle,
    required this.subtitle,
    required this.aliases,
    required this.rect,
  });
}

// Room hotspot definitions aligned directly to the Figma 339.36 x 416.64 maps.
const Map<String, List<_MapRoomSpot>> _kFloorRooms = {
  '17': [
    _MapRoomSpot(
      id: '1704',
      displayTitle: 'Room 1704',
      subtitle: 'Classroom',
      aliases: ['1704', 'Room 1704'],
      rect: Rect.fromLTWH(14.56, 14.56, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1702',
      displayTitle: 'Room 1702',
      subtitle: 'Classroom',
      aliases: ['1702', 'Room 1702'],
      rect: Rect.fromLTWH(14.56, 103.04, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1703',
      displayTitle: 'Room 1703',
      subtitle: 'Classroom',
      aliases: ['1703', 'Room 1703'],
      rect: Rect.fromLTWH(14.56, 224.00, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1701',
      displayTitle: 'Room 1701',
      subtitle: 'Classroom',
      aliases: ['1701', 'Room 1701'],
      rect: Rect.fromLTWH(14.56, 312.48, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1706A',
      displayTitle: 'Room 1706A',
      subtitle: 'Library',
      aliases: ['1706A', 'Room 1706A', '1706 Library'],
      rect: Rect.fromLTWH(115.36, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1706B',
      displayTitle: 'Room 1706B',
      subtitle: 'Stock Room',
      aliases: ['1706B', 'Room 1706B', '1706 Stock Room'],
      rect: Rect.fromLTWH(115.36, 79.52, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1710',
      displayTitle: 'Room 1710',
      subtitle: 'Lab',
      aliases: ['1710', 'Room 1710'],
      rect: Rect.fromLTWH(169.12, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1714',
      displayTitle: 'Room 1714',
      subtitle: 'Lab',
      aliases: ['1714', 'Room 1714'],
      rect: Rect.fromLTWH(169.12, 79.52, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1713',
      displayTitle: 'Room 1713',
      subtitle: 'Lab',
      aliases: ['1713', 'Room 1713'],
      rect: Rect.fromLTWH(169.12, 297.92, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1705',
      displayTitle: 'Room 1705',
      subtitle: 'Lab',
      aliases: ['1705', 'Room 1705'],
      rect: Rect.fromLTWH(115.36, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1707',
      displayTitle: 'Room 1707',
      subtitle: 'Lab',
      aliases: ['1707', 'Room 1707'],
      rect: Rect.fromLTWH(169.12, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1712',
      displayTitle: 'Room 1712',
      subtitle: 'Faculty Room',
      aliases: ['1712', 'Room 1712'],
      rect: Rect.fromLTWH(256.48, 14.56, 68.32, 143.36),
    ),
    _MapRoomSpot(
      id: '1715',
      displayTitle: 'Room 1715',
      subtitle: 'Lab',
      aliases: ['1715', 'Room 1715'],
      rect: Rect.fromLTWH(256.48, 189.28, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1711',
      displayTitle: 'Room 1711',
      subtitle: 'Lab',
      aliases: ['1711', 'Room 1711'],
      rect: Rect.fromLTWH(256.48, 259.84, 68.32, 70.56),
    ),
    _MapRoomSpot(
      id: '1709',
      displayTitle: 'Room 1709',
      subtitle: 'Classroom',
      aliases: ['1709', 'Room 1709'],
      rect: Rect.fromLTWH(256.48, 329.28, 68.32, 71.68),
    ),
  ],
  '18': [
    _MapRoomSpot(
      id: '1804',
      displayTitle: 'Room 1804',
      subtitle: 'Lab',
      aliases: ['1804', 'Room 1804'],
      rect: Rect.fromLTWH(14.56, 14.56, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1802',
      displayTitle: 'Room 1802',
      subtitle: 'Lab',
      aliases: ['1802', 'Room 1802'],
      rect: Rect.fromLTWH(14.56, 103.04, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1803',
      displayTitle: 'Room 1803',
      subtitle: 'Classroom',
      aliases: ['1803', 'Room 1803'],
      rect: Rect.fromLTWH(14.56, 224.00, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1801',
      displayTitle: 'Room 1801',
      subtitle: 'Classroom',
      aliases: ['1801', 'Room 1801'],
      rect: Rect.fromLTWH(14.56, 312.48, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1806',
      displayTitle: 'Room 1806',
      subtitle: 'Lab',
      aliases: ['1806', 'Room 1806'],
      rect: Rect.fromLTWH(115.36, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1808',
      displayTitle: 'Room 1808',
      subtitle: 'Lab',
      aliases: ['1808', 'Room 1808'],
      rect: Rect.fromLTWH(169.12, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1814',
      displayTitle: 'Room 1814',
      subtitle: 'Lab',
      aliases: ['1814', 'Room 1814'],
      rect: Rect.fromLTWH(169.12, 79.52, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1813',
      displayTitle: 'Room 1813',
      subtitle: 'Lab',
      aliases: ['1813', 'Room 1813'],
      rect: Rect.fromLTWH(169.12, 297.92, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1805',
      displayTitle: 'Room 1805',
      subtitle: 'Lab',
      aliases: ['1805', 'Room 1805'],
      rect: Rect.fromLTWH(115.36, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1807',
      displayTitle: 'Room 1807',
      subtitle: 'Lab',
      aliases: ['1807', 'Room 1807'],
      rect: Rect.fromLTWH(169.12, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1810',
      displayTitle: 'Room 1810',
      subtitle: 'Lab',
      aliases: ['1810', 'Room 1810'],
      rect: Rect.fromLTWH(256.48, 14.56, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1812',
      displayTitle: 'Room 1812',
      subtitle: 'Lab',
      aliases: ['1812', 'Room 1812'],
      rect: Rect.fromLTWH(256.48, 85.12, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1815',
      displayTitle: 'Room 1815',
      subtitle: 'Lab',
      aliases: ['1815', 'Room 1815'],
      rect: Rect.fromLTWH(256.48, 188.16, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1811',
      displayTitle: 'Room 1811',
      subtitle: 'Lab',
      aliases: ['1811', 'Room 1811'],
      rect: Rect.fromLTWH(256.48, 258.72, 68.32, 70.56),
    ),
    _MapRoomSpot(
      id: '1809',
      displayTitle: 'Room 1809',
      subtitle: 'Lab',
      aliases: ['1809', 'Room 1809'],
      rect: Rect.fromLTWH(256.48, 328.16, 68.32, 72.80),
    ),
  ],
  '19': [
    _MapRoomSpot(
      id: '1904',
      displayTitle: 'Room 1904',
      subtitle: 'Classroom',
      aliases: ['1904', 'Room 1904'],
      rect: Rect.fromLTWH(14.56, 14.56, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1902',
      displayTitle: 'Room 1902',
      subtitle: 'Classroom',
      aliases: ['1902', 'Room 1902'],
      rect: Rect.fromLTWH(14.56, 103.04, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1903',
      displayTitle: 'Room 1903',
      subtitle: 'Classroom',
      aliases: ['1903', 'Room 1903'],
      rect: Rect.fromLTWH(14.56, 224.00, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1901',
      displayTitle: 'Room 1901',
      subtitle: 'Classroom',
      aliases: ['1901', 'Room 1901'],
      rect: Rect.fromLTWH(14.56, 312.48, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '1906',
      displayTitle: 'Room 1906',
      subtitle: 'Lab',
      aliases: ['1906', 'Room 1906'],
      rect: Rect.fromLTWH(115.36, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: 'Bibliotech.AI',
      displayTitle: 'Bibliotech.AI',
      subtitle: 'Library',
      aliases: ['Bibliotech.AI', 'Bibliotech', 'Room Bibliotech.AI'],
      rect: Rect.fromLTWH(169.12, 43.68, 64.96, 109.76),
    ),
    _MapRoomSpot(
      id: '1913',
      displayTitle: 'Room 1913',
      subtitle: 'Lab',
      aliases: ['1913', 'Room 1913'],
      rect: Rect.fromLTWH(169.12, 297.92, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1905',
      displayTitle: 'Room 1905',
      subtitle: 'Lab',
      aliases: ['1905', 'Room 1905'],
      rect: Rect.fromLTWH(115.36, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1907',
      displayTitle: 'Room 1907',
      subtitle: 'Lab',
      aliases: ['1907', 'Room 1907'],
      rect: Rect.fromLTWH(169.12, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '1910',
      displayTitle: 'Room 1910',
      subtitle: 'Classroom',
      aliases: ['1910', 'Room 1910'],
      rect: Rect.fromLTWH(256.48, 14.56, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1912',
      displayTitle: 'Room 1912',
      subtitle: 'Classroom',
      aliases: ['1912', 'Room 1912'],
      rect: Rect.fromLTWH(256.48, 85.12, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1915',
      displayTitle: 'Room 1915',
      subtitle: 'Classroom',
      aliases: ['1915', 'Room 1915'],
      rect: Rect.fromLTWH(256.48, 188.16, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '1911',
      displayTitle: 'Room 1911',
      subtitle: 'Classroom',
      aliases: ['1911', 'Room 1911'],
      rect: Rect.fromLTWH(256.48, 258.72, 68.32, 70.56),
    ),
    _MapRoomSpot(
      id: '1909',
      displayTitle: 'Room 1909',
      subtitle: 'Classroom',
      aliases: ['1909', 'Room 1909'],
      rect: Rect.fromLTWH(256.48, 328.16, 68.32, 72.80),
    ),
  ],
  '20': [
    _MapRoomSpot(
      id: '2004',
      displayTitle: 'Room 2004',
      subtitle: 'Classroom',
      aliases: ['2004', 'Room 2004'],
      rect: Rect.fromLTWH(14.56, 14.56, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '2002',
      displayTitle: 'Room 2002',
      subtitle: 'Classroom',
      aliases: ['2002', 'Room 2002'],
      rect: Rect.fromLTWH(14.56, 103.04, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: 'Common Area',
      displayTitle: 'Common Area',
      subtitle: 'Common Area',
      aliases: ['Common Area', 'Room Common Area'],
      rect: Rect.fromLTWH(14.56, 224.00, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: 'Guidance Counseling',
      displayTitle: 'Guidance Counseling',
      subtitle: 'Office',
      aliases: ['Guidance Counseling', 'Guidance', 'Room Guidance Counseling'],
      rect: Rect.fromLTWH(14.56, 312.48, 68.32, 89.60),
    ),
    _MapRoomSpot(
      id: '2006',
      displayTitle: 'Room 2006',
      subtitle: 'Classroom',
      aliases: ['2006', 'Room 2006'],
      rect: Rect.fromLTWH(115.36, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '2008',
      displayTitle: 'Room 2008',
      subtitle: 'Classroom',
      aliases: ['2008', 'Room 2008'],
      rect: Rect.fromLTWH(169.12, 43.68, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '2012',
      displayTitle: 'Room 2012',
      subtitle: 'Classroom',
      aliases: ['2012', 'Room 2012'],
      rect: Rect.fromLTWH(169.12, 79.52, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '2013',
      displayTitle: 'Room 2013',
      subtitle: 'MPR',
      aliases: ['2013', 'Room 2013'],
      rect: Rect.fromLTWH(169.12, 297.92, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '2005',
      displayTitle: 'Room 2005',
      subtitle: 'Office',
      aliases: ['2005', 'Room 2005'],
      rect: Rect.fromLTWH(115.36, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '2007',
      displayTitle: 'Room 2007',
      subtitle: 'Office',
      aliases: ['2007', 'Room 2007'],
      rect: Rect.fromLTWH(169.12, 333.76, 53.76, 36.96),
    ),
    _MapRoomSpot(
      id: '2010',
      displayTitle: 'Room 2010',
      subtitle: 'Classroom',
      aliases: ['2010', 'Room 2010'],
      rect: Rect.fromLTWH(256.48, 14.56, 68.32, 143.36),
    ),
    _MapRoomSpot(
      id: '2015',
      displayTitle: 'Room 2015',
      subtitle: 'Classroom',
      aliases: ['2015', 'Room 2015'],
      rect: Rect.fromLTWH(256.48, 189.28, 68.32, 71.68),
    ),
    _MapRoomSpot(
      id: '2011',
      displayTitle: 'Room 2011',
      subtitle: 'Classroom',
      aliases: ['2011', 'Room 2011'],
      rect: Rect.fromLTWH(256.48, 259.84, 68.32, 70.56),
    ),
    _MapRoomSpot(
      id: '2009',
      displayTitle: 'Room 2009',
      subtitle: 'Classroom',
      aliases: ['2009', 'Room 2009'],
      rect: Rect.fromLTWH(256.48, 329.28, 68.32, 71.68),
    ),
  ],
};

// Opens the Figma-matched "Choose a room" interactive map bottom sheet for Report forms.
Future<String?> showLocationMapPickerSheet(
  BuildContext context, {
  String? selectedLocation,
  List<LocationRoom> firestoreRooms = const [],
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _LocationMapPickerSheet(
      selectedLocation: selectedLocation,
      firestoreRooms: firestoreRooms,
    ),
  );
}

// Interactive CICS Map tab displaying 17th-20th floor plans with zoom, live item badges, and room item overlays.
class CicsMapView extends StatefulWidget {
  final HomeViewModel? homeViewModel;
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmail;
  final String? photoUrl;
  final int unreadNotifications;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onOpenActivity;
  final ValueChanged<FoundItem>? onMessagePoster;

  const CicsMapView({
    super.key,
    this.homeViewModel,
    this.currentUserId = '',
    this.currentUserName = 'Thomasian',
    this.currentUserEmail = '',
    this.photoUrl,
    this.unreadNotifications = 0,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onOpenActivity,
    this.onMessagePoster,
  });

  @override
  State<CicsMapView> createState() => _CicsMapViewState();
}

class _CicsMapViewState extends State<CicsMapView> {
  final TransformationController _transformController =
      TransformationController();
  final GlobalKey _viewportKey = GlobalKey();
  String _selectedFloor = '17';
  String? _selectedRoomId;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _selectFloor(String floor) {
    if (_selectedFloor == floor) return;
    setState(() {
      _selectedFloor = floor;
      _selectedRoomId = null;
      _transformController.value = Matrix4.identity();
    });
  }

  void _zoomBy(double factor) {
    final currentScale = _transformController.value.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(1.0, 2.8);
    if ((targetScale - currentScale).abs() < 0.01) return;

    if (targetScale <= 1.01) {
      _transformController.value = Matrix4.identity();
      return;
    }

    final box = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    final size = box?.size ?? const Size(300, 368);
    final focalX = size.width / 2;
    final focalY = size.height / 2;
    final ratio = targetScale / currentScale;

    final next = _transformController.value.clone();
    next.translateByDouble(focalX, focalY, 0, 1);
    next.scaleByDouble(ratio, ratio, 1, 1);
    next.translateByDouble(-focalX, -focalY, 0, 1);
    _transformController.value = next;
  }

  Future<void> _onRoomTap(
    BuildContext context,
    _MapRoomSpot spot,
    List<FoundItem> items,
  ) async {
    setState(() => _selectedRoomId = spot.id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _RoomItemsOverlay(
        floor: _selectedFloor,
        spot: spot,
        items: items,
        onItemTap: (item) {
          Navigator.of(context).pop();
          showItemDetailsSheet(
            context,
            item: item,
            currentUserId: widget.currentUserId,
            currentUserName: widget.currentUserName,
            currentUserEmail: widget.currentUserEmail,
            currentUserPhotoUrl: widget.photoUrl,
            onOpenActivity: widget.onOpenActivity,
            onMessagePoster: widget.onMessagePoster == null
                ? null
                : () => widget.onMessagePoster!(item),
          );
        },
      ),
    );
    if (mounted) {
      setState(() => _selectedRoomId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final listenable = widget.homeViewModel ?? ValueNotifier<int>(0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controlBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final controlBorder = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          ICSearchHeader(
            photoUrl: widget.photoUrl,
            unreadNotifications: widget.unreadNotifications,
            onNotificationsTap: widget.onNotificationsTap,
            onProfileTap: widget.onProfileTap,
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: listenable,
              builder: (context, _) {
                final rooms = _kFloorRooms[_selectedFloor] ?? const [];
                final roomCounts = <String, int>{};
                final roomItemsMap = <String, List<FoundItem>>{};

                for (final spot in rooms) {
                  final matched =
                      widget.homeViewModel?.itemsForRoom(spot.aliases) ??
                          const [];
                  roomItemsMap[spot.id] = matched;
                  if (matched.isNotEmpty) {
                    roomCounts[spot.id] = matched.length;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 108),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CICS Map',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Navigate the 17th–20th floors of Frassati',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_selectedFloor}th Floor',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontSize: 18),
                                ),
                                Text(
                                  'Tap a room to view its items',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Layout is simplified',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: _kMapWidth / _kMapHeight,
                                  child: _FloorPlanViewport(
                                    key: _viewportKey,
                                    floor: _selectedFloor,
                                    rooms: rooms,
                                    selectedRoomId: _selectedRoomId,
                                    roomCounts: roomCounts,
                                    transformationController:
                                        _transformController,
                                    onRoomTap: (spot) => _onRoomTap(
                                      context,
                                      spot,
                                      roomItemsMap[spot.id] ?? const [],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 52,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: controlBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: controlBorder),
                                  ),
                                  child: Column(
                                    children: [
                                      for (final floor in _kFloors)
                                        GestureDetector(
                                          key: ValueKey('map_floor_$floor'),
                                          onTap: () => _selectFloor(floor),
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 9,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _selectedFloor == floor
                                                  ? AppColors.mainRed
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              '${floor}th',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight:
                                                    _selectedFloor == floor
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                color: _selectedFloor == floor
                                                    ? Colors.white
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: 52,
                                  decoration: BoxDecoration(
                                    color: controlBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: controlBorder),
                                  ),
                                  child: Column(
                                    children: [
                                      InkWell(
                                        key: const ValueKey('map_zoom_in_btn'),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          top: Radius.circular(14),
                                        ),
                                        onTap: () => _zoomBy(1.35),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          child: Icon(
                                            Icons.add_rounded,
                                            size: 20,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                        ),
                                      ),
                                      Divider(
                                        height: 1,
                                        thickness: 0.8,
                                        color: controlBorder,
                                      ),
                                      InkWell(
                                        key: const ValueKey('map_zoom_out_btn'),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          bottom: Radius.circular(14),
                                        ),
                                        onTap: () => _zoomBy(1 / 1.35),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          child: Icon(
                                            Icons.remove_rounded,
                                            size: 20,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _LegendChip(
                            indicator: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkCardSurface
                                    : AppColors.cardSurface,
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(color: controlBorder),
                              ),
                            ),
                            label: 'Room',
                          ),
                          const SizedBox(width: 16),
                          _LegendChip(
                            indicator: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.mainRed,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            label: 'Selected',
                          ),
                          const SizedBox(width: 16),
                          _LegendChip(
                            indicator: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.mainRed,
                                shape: BoxShape.circle,
                              ),
                            ),
                            label: 'Items found',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FloorPlanViewport extends StatelessWidget {
  final String floor;
  final List<_MapRoomSpot> rooms;
  final String? selectedRoomId;
  final Map<String, int> roomCounts;
  final TransformationController? transformationController;
  final ValueChanged<_MapRoomSpot> onRoomTap;

  const _FloorPlanViewport({
    super.key,
    required this.floor,
    required this.rooms,
    this.selectedRoomId,
    this.roomCounts = const {},
    this.transformationController,
    required this.onRoomTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final assetPath = isDark
        ? 'assets/images/maps/floor_${floor}_dark.png'
        : 'assets/images/maps/floor_$floor.png';
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.mapRoomBorder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: 0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InteractiveViewer(
          transformationController: transformationController,
          minScale: 1.0,
          maxScale: 2.8,
          boundaryMargin: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              final sx = w / _kMapWidth;
              final sy = h / _kMapHeight;

              return Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      assetPath,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                  for (final spot in rooms)
                    Positioned(
                      left: spot.rect.left * sx,
                      top: spot.rect.top * sy,
                      width: spot.rect.width * sx,
                      height: spot.rect.height * sy,
                      child: GestureDetector(
                        key: ValueKey('map_room_${spot.id}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onRoomTap(spot),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          decoration: BoxDecoration(
                            color: selectedRoomId == spot.id
                                ? AppColors.mainRed.withValues(alpha: 0.16)
                                : Colors.transparent,
                            border: selectedRoomId == spot.id
                                ? Border.all(
                                    color: AppColors.mainRed,
                                    width: 1.8,
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: (roomCounts[spot.id] ?? 0) > 0
                              ? Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: Container(
                                      height: 15,
                                      constraints: const BoxConstraints(
                                        minWidth: 15,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: AppColors.mainRed,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        roomCounts[spot.id]! > 9
                                            ? '9+'
                                            : '${roomCounts[spot.id]}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          height: 1.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoomItemsOverlay extends StatelessWidget {
  final String floor;
  final _MapRoomSpot spot;
  final List<FoundItem> items;
  final ValueChanged<FoundItem> onItemTap;

  const _RoomItemsOverlay({
    required this.floor,
    required this.spot,
    required this.items,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final closeBg = isDark ? AppColors.darkBorder : AppColors.scaffoldBackground;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.62;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spot.displayTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${floor}th Floor • ${spot.subtitle}',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: closeBg,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      key: const ValueKey('room_overlay_close_btn'),
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${items.length} active item${items.length == 1 ? '' : 's'} in this room',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 26,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkScaffoldBackground
                        : AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderLight,
                    ),
                  ),
                  child: Text(
                    'No found items currently reported in ${spot.displayTitle}.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return FoundItemCard(
                        item: item,
                        onTap: () => onItemTap(item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationMapPickerSheet extends StatefulWidget {
  final String? selectedLocation;
  final List<LocationRoom> firestoreRooms;

  const _LocationMapPickerSheet({
    this.selectedLocation,
    this.firestoreRooms = const [],
  });

  @override
  State<_LocationMapPickerSheet> createState() =>
      _LocationMapPickerSheetState();
}

class _LocationMapPickerSheetState extends State<_LocationMapPickerSheet> {
  final TransformationController _transformController =
      TransformationController();
  late String _floor;
  String? _selectedRoomId;

  @override
  void initState() {
    super.initState();
    _floor = '17';
    final current = (widget.selectedLocation ?? '').trim();
    if (current.isNotEmpty) {
      final targetKey = HomeViewModel.normalizeRoomKey(current);
      for (final entry in _kFloorRooms.entries) {
        for (final spot in entry.value) {
          final matches = spot.aliases
              .map(HomeViewModel.normalizeRoomKey)
              .contains(targetKey);
          if (matches) {
            _floor = entry.key;
            _selectedRoomId = spot.id;
            return;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  String _resolveRoomResult(_MapRoomSpot spot) {
    final aliasKeys = spot.aliases.map(HomeViewModel.normalizeRoomKey).toSet();
    for (final room in widget.firestoreRooms) {
      if (aliasKeys.contains(HomeViewModel.normalizeRoomKey(room.roomId)) ||
          aliasKeys
              .contains(HomeViewModel.normalizeRoomKey(room.displayName))) {
        return room.displayName;
      }
    }
    return spot.displayTitle;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardSurface : AppColors.cardSurface;
    final barBg = isDark
        ? AppColors.darkScaffoldBackground
        : AppColors.scaffoldBackground;
    final closeBg = isDark ? AppColors.darkBorder : AppColors.scaffoldBackground;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;
    final rooms = _kFloorRooms[_floor] ?? const [];

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.84,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Choose a room',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 20),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: closeBg,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      key: const ValueKey('location_picker_close_btn'),
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              Text(
                'Switch floors, then tap a room to set the location.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: barBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    for (final floor in _kFloors)
                      Expanded(
                        child: GestureDetector(
                          key: ValueKey('picker_floor_$floor'),
                          onTap: () => setState(() {
                            _floor = floor;
                            _transformController.value = Matrix4.identity();
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _floor == floor
                                  ? AppColors.mainRed
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${floor}th',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: _floor == floor
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: _floor == floor
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 330),
                  child: AspectRatio(
                    aspectRatio: _kMapWidth / _kMapHeight,
                    child: _FloorPlanViewport(
                      floor: _floor,
                      rooms: rooms,
                      selectedRoomId: _selectedRoomId,
                      transformationController: _transformController,
                      onRoomTap: (spot) =>
                          Navigator.of(context).pop(_resolveRoomResult(spot)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CustomPaint(
                    size: const Size(14, 10),
                    painter: _DashedRectPainter(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.subText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Dotted areas aren’t selectable',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                key: const ValueKey('picker_other_location_btn'),
                onTap: () => Navigator.of(context).pop('Other'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: widget.selectedLocation == 'Other'
                        ? AppColors.mainRed.withValues(alpha: 0.08)
                        : cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: widget.selectedLocation == 'Other'
                          ? AppColors.mainRed
                          : borderColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Other',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const Spacer(),
                      Text(
                        'Location not on the map',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final Widget indicator;
  final String label;

  const _LegendChip({
    required this.indicator,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 11.5,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ],
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;

  const _DashedRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const dash = 2.5;
    const gap = 2.0;

    void drawDashedLine(Offset start, Offset end) {
      final total = (end - start).distance;
      final dir = (end - start) / total;
      double pos = 0;
      while (pos < total) {
        final next = (pos + dash).clamp(0.0, total);
        canvas.drawLine(start + dir * pos, start + dir * next, paint);
        pos += dash + gap;
      }
    }

    drawDashedLine(Offset.zero, Offset(size.width, 0));
    drawDashedLine(Offset(size.width, 0), Offset(size.width, size.height));
    drawDashedLine(Offset(size.width, size.height), Offset(0, size.height));
    drawDashedLine(Offset(0, size.height), Offset.zero);
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color;
}
