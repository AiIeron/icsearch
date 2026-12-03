import 'package:material_ui/material_ui.dart';

import '../../core/widgets/placeholder_tab_view.dart';

// Bare-bones Chats tab placeholder (to be implemented in a future commit).
class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderTabView(
      title: 'Chats',
      subtitle: 'Direct messages for item claims will appear here.',
      icon: Icons.chat_bubble_outline_rounded,
    );
  }
}
