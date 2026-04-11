// lib/screens/home/people_tab.dart
// People tab – contact list with online status and quick-chat tap.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/message_model.dart';
import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/mock_data.dart';
import '../../widgets/common/banja_avatar.dart';
import '../chat/chat_screen.dart';

class PeopleTab extends StatefulWidget {
  const PeopleTab({super.key});

  @override
  State<PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends State<PeopleTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ext = theme.extension<BanjaThemeExtension>()!;

    final online = mockContacts.where((u) => u.isOnline).toList();
    final filtered = _query.isEmpty
        ? mockContacts
        : mockContacts
            .where((u) =>
                u.name.toLowerCase().contains(_query.toLowerCase()) ||
                u.phoneNumber.contains(_query))
            .toList();

    return CustomScrollView(
      slivers: [
        // Search bar
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: CupertinoSearchTextField(
              placeholder: 'Tafuta watu…',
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

        // Online now section
        if (_query.isEmpty && online.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                'ONLINE NOW',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ext.textSecondary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 88,
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: online.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 16),
                itemBuilder: (context, i) {
                  final user = online[i];
                  return GestureDetector(
                    onTap: () =>
                        _openOrCreateChat(context, user),
                    child: Column(
                      children: [
                        BanjaAvatar(user: user, radius: 28),
                        const SizedBox(height: 6),
                        Text(
                          user.name.split(' ')[0],
                          style: TextStyle(
                              fontSize: 12, color: ext.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],

        // All contacts
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'CONTACTS ON BANJA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ext.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),

        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index >= filtered.length) return null;
              final user = filtered[index];
              return Column(
                children: [
                  ListTile(
                    leading: BanjaAvatar(user: user, radius: 24),
                    title: Text(
                      user.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      user.isOnline
                          ? 'Online'
                          : user.bio ?? user.phoneNumber,
                      style: TextStyle(
                        fontSize: 13,
                        color: user.isOnline
                            ? BanjaColors.online
                            : ext.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(CupertinoIcons.phone_fill,
                              color: BanjaColors.accent, size: 20),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(CupertinoIcons.chat_bubble_fill,
                              color: BanjaColors.sentBubble, size: 20),
                          onPressed: () =>
                              _openOrCreateChat(context, user),
                        ),
                      ],
                    ),
                  ),
                  if (index < filtered.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 72),
                      child: Divider(height: 0.5, color: ext.divider),
                    ),
                ],
              );
            },
            childCount: filtered.length,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  /// Find existing 1:1 chat with user, or navigate anyway (create in v2)
  void _openOrCreateChat(BuildContext context, BanjaUser user) {
    final provider = context.read<ChatProvider>();
    final existing = provider.chats.firstWhere(
      (c) =>
          c.type == ChatType.oneOnOne &&
          c.participants.any((p) => p.id == user.id),
      orElse: () => provider.chats.first,
    );
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => ChatScreen(chatId: existing.id),
      ),
    );
  }
}