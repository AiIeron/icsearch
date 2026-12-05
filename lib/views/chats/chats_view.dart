import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../models/chat_models.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../../viewmodels/chats_viewmodel.dart';
import 'chat_room_view.dart';

// Chats tab displaying report-linked conversation.
class ChatsView extends StatefulWidget {
  final ChatsViewModel viewModel;
  final String currentUserName;
  final String currentUserEmail;
  final String? currentUserPhotoUrl;
  final bool notificationsEnabled;
  final int unreadNotifications;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final ActivityViewModel? activityViewModel;

  const ChatsView({
    super.key,
    required this.viewModel,
    this.currentUserName = 'Thomasian',
    this.currentUserEmail = '',
    this.currentUserPhotoUrl,
    this.notificationsEnabled = true,
    this.unreadNotifications = 0,
    this.onNotificationsTap,
    this.onProfileTap,
    this.activityViewModel,
  });

  @override
  State<ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<ChatsView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.viewModel.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: widget.viewModel,
          builder: (ctx, _) {
            final active = widget.viewModel.filter;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Filter Chats',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        if (widget.viewModel.hasActiveFilters)
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.viewModel.clearFilters();
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('Reset all'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final f in ChatFilter.values)
                          ChoiceChip(
                            label: Text(f.label),
                            selected: active == f,
                            onSelected: (_) {
                              widget.viewModel.setFilter(f);
                              Navigator.of(ctx).pop();
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmAndDeleteChat(
    BuildContext context,
    ChatThread thread,
    String otherName,
  ) async {
    final confirm = await AppPrompt.showAnimatedDialog<bool>(
      context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.darkCardSurface : AppColors.cardSurface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Delete Conversation?'),
          content: Text(
            'Remove your conversation with $otherName about "${thread.itemName}" from your chats? It will reappear if they message you again.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: ValueKey('confirm_delete_chat_${thread.id}'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;
    try {
      await widget.viewModel.deleteChat(thread.id);
    } catch (e) {
      if (!context.mounted) return;
      await AppPrompt.showError(
        context,
        title: 'Delete Failed',
        message: 'Could not delete conversation. ($e)',
      );
    }
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return DateFormat('h:mm a').format(dt).toLowerCase();
    }
    return DateFormat('MMM d').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final badgeCount =
        widget.notificationsEnabled ? widget.unreadNotifications : 0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final threads = vm.filteredThreads;

          return Column(
            children: [
              ICSearchHeader(
                photoUrl: widget.currentUserPhotoUrl,
                unreadNotifications: badgeCount,
                onNotificationsTap: widget.onNotificationsTap,
                onProfileTap: widget.onProfileTap,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chats',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Message posters and claimers about found items.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    SearchFilterBar(
                      inputKey: const ValueKey('chats_search_input'),
                      filterButtonKey: const ValueKey('chats_filter_button'),
                      controller: _searchController,
                      hintText: 'Search chats',
                      hasActiveFilter: vm.filter != ChatFilter.all,
                      onChanged: vm.setSearchQuery,
                      onFilterTap: () => _showFilterSheet(context),
                      onClearTap: () {
                        _searchController.clear();
                        vm.setSearchQuery('');
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : vm.errorMessage != null
                        ? _ChatsEmptyBox(message: vm.errorMessage!)
                        : threads.isEmpty
                            ? _ChatsEmptyBox(
                                message: vm.hasActiveFilters
                                    ? 'No chats match your search.'
                                    : 'No conversations yet. Message a poster from any found item!',
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  6,
                                  16,
                                  114,
                                ),
                                itemCount: threads.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 6),
                                itemBuilder: (context, index) {
                                  final thread = threads[index];
                                  final otherId =
                                      thread.otherUserId(vm.currentUserId);
                                  final otherName =
                                      thread.otherUserName(vm.currentUserId);
                                  final otherPhoto =
                                      thread.otherUserPhotoUrl(vm.currentUserId);
                                  final isUnread =
                                      thread.isUnreadFor(vm.currentUserId);
                                  final preview =
                                      thread.lastMessage.trim().isEmpty
                                          ? 'No messages yet'
                                          : thread.lastMessage.trim();

                                  return InkWell(
                                    key: ValueKey('chat_thread_${thread.id}'),
                                    onLongPress: () => _confirmAndDeleteChat(
                                      context,
                                      thread,
                                      otherName,
                                    ),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ChatRoomView(
                                          thread: thread,
                                          currentUserId: vm.currentUserId,
                                          currentUserName:
                                              widget.currentUserName,
                                          currentUserEmail:
                                              widget.currentUserEmail,
                                          currentUserPhotoUrl:
                                              widget.currentUserPhotoUrl,
                                          activityViewModel:
                                              widget.activityViewModel,
                                        ),
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          LiveUserAvatar(
                                            userId: otherId,
                                            fallbackPhotoUrl: otherPhoto,
                                            size: 50,
                                            backgroundColor:
                                                const Color(0xFFE0E0E0),
                                            iconColor: AppColors.subText,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  otherName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                        fontSize: 15.5,
                                                        fontWeight: isUnread
                                                            ? FontWeight.w700
                                                            : FontWeight.w600,
                                                      ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${thread.itemName} - $preview',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                        fontSize: 12.5,
                                                        fontWeight: isUnread
                                                            ? FontWeight.w600
                                                            : FontWeight.w400,
                                                        color: isUnread
                                                            ? Theme.of(context)
                                                                .colorScheme
                                                                .onSurface
                                                            : null,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                _formatTime(
                                                  thread.lastMessageAt,
                                                ),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(fontSize: 12),
                                              ),
                                              if (isUnread) ...[
                                                const SizedBox(height: 5),
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: AppColors.mainRed,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChatsEmptyBox extends StatelessWidget {
  final String message;

  const _ChatsEmptyBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 114),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.mainRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 30,
                color: AppColors.mainRed,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
