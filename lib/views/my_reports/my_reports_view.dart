import 'package:material_ui/material_ui.dart';

import '../../core/widgets/placeholder_tab_view.dart';

// Bare-bones My Reports tab placeholder (to be implemented in a future commit).
class MyReportsView extends StatelessWidget {
  const MyReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderTabView(
      title: 'My Reports',
      subtitle: 'Your submitted reports and claim requests will appear here.',
      icon: Icons.format_list_bulleted_rounded,
    );
  }
}
