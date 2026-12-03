import 'package:material_ui/material_ui.dart';

import '../../core/widgets/placeholder_tab_view.dart';

// Bare-bones Report Submission tab placeholder (to be implemented in a future commit).
class ReportSubmissionView extends StatelessWidget {
  const ReportSubmissionView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderTabView(
      title: 'Report a Found Item',
      subtitle: 'Report submission form will be implemented here.',
      icon: Icons.add_box_outlined,
    );
  }
}
