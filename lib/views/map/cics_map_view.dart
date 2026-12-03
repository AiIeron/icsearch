import 'package:material_ui/material_ui.dart';

import '../../core/widgets/placeholder_tab_view.dart';

// Bare-bones CICS Map tab placeholder (to be implemented in a future commit).
class CicsMapView extends StatelessWidget {
  const CicsMapView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderTabView(
      title: 'CICS Map',
      subtitle: 'Interactive Frassati floor map will appear here.',
      icon: Icons.map_outlined,
    );
  }
}
