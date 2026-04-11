// lib/screens/home/chats_tab.dart
// Chats tab: search bar + scrollable chat list.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/message_model.dart';
import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/home/chat_list_tile.dart';
import '../chat/chat_screen.dart';

class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ext = theme.extension<BanjaThemeExtension>()!;

    return Consumer<ChatProvider>(
      builder: (context, provider, _) {
        // Filter chats by search query
        final all = provider.chats;
        final filtered = _query.isEmpty
            ? all
            : all.where((c) {
                final name = c.displayName('me').toLowerCase();
                final last =
                    c.lastMessage?.text.toLowerCase() ?? '';
                return name.contains(_query.toLowerCase()) ||
                    last.contains(_query.toLowerCase());
              }).toList();

        return CustomScrollView(
          slivers: [
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: CupertinoSearchTextField(
                  placeholder: 'Tafuta mazungumzo…',
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(
                    color: isDark
                        ? BanjaColors.textPrimaryDark
                        : BanjaColors.textPrimaryLight,
                  ),
                  backgroundColor:
                      isDark ? BanjaColors.surfaceDark : BanjaColors.surfaceLight,
                ),
              ),
            ),

            // Pinned chats header (if any)
            if (filtered.any((c) => c.isPinned))
              SliverToBoxAdapter(
                child: _SectionHeader(
                    label: 'PINNED', ext: ext),
              ),

            // Pinned
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final pinned =
                      filtered.where((c) => c.isPinned).toList();
                  if (index >= pinned.length) return null;
                  return _chatTile(context, pinned[index]);
                },
                childCount:
                    filtered.where((c) => c.isPinned).length,
              ),
            ),

            // All chats header
            SliverToBoxAdapter(
              child: _SectionHeader(label: 'ALL MESSAGES', ext: ext),
            ),

            // Chat list
            if (filtered.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off_rounded,
                          size: 60, color: ext.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'Hakuna mazungumzo',
                        style: TextStyle(
                            color: ext.textSecondary, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final unpinned =
                        filtered.where((c) => !c.isPinned).toList();
                    if (index >= unpinned.length) return null;
                    final chat = unpinned[index];
                    return Column(
                      children: [
                        _chatTile(context, chat),
                        if (index < unpinned.length - 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 72),
                            child: Divider(
                                height: 0.5,
                                color: ext.divider),
                          ),
                      ],
                    );
                  },
                  childCount:
                      filtered.where((c) => !c.isPinned).length,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _chatTile(BuildContext context, Chat chat) {
    return Dismissible(
      key: Key(chat.id),
      background: _swipeAction(
          context: context,
          color: BanjaColors.sentBubble,
          icon: Icons.push_pin_rounded,
          label: chat.isPinned ? 'Unpin' : 'Pin',
          alignment: Alignment.centerLeft),
      secondaryBackground: _swipeAction(
          context: context,
          color: Colors.red,
          icon: CupertinoIcons.delete_solid,
          label: 'Delete',
          alignment: Alignment.centerRight),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          context.read<ChatProvider>().togglePin(chat.id);
          return false; // don't dismiss, just toggle pin
        }
        return false; // TODO: delete chat
      },
      child: ChatListTile(
        chat: chat,
        onTap: () => Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => ChatScreen(chatId: chat.id),
          ),
        ),
      ),
    );
  }

  Widget _swipeAction({
    required BuildContext context,
    required Color color,
    required IconData icon,
    required String label,
    required Alignment alignment,
  }) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.ext});
  final String label;
  final BanjaThemeExtension ext;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ext.textSecondary,
            letterSpacing: 0.6,
          ),
        ),
      );
}