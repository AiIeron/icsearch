import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common_widgets.dart';

// CICS Map tab sharing the crimson ICSearch top header and awaiting
// the interactive Frassati floor plan in a future commit.
class CicsMapView extends StatelessWidget {
  final String? photoUrl;
  final int unreadNotifications;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  const CicsMapView({
    super.key,
    this.photoUrl,
    this.unreadNotifications = 0,
    this.onNotificationsTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          ICSearchHeader(
            photoUrl: photoUrl,
            unreadNotifications: unreadNotifications,
            onNotificationsTap: onNotificationsTap,
            onProfileTap: onProfileTap,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
