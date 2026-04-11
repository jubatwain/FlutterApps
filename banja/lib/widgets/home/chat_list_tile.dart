// lib/widgets/home/chat_list_tile.dart
// Single row in the chat list – WhatsApp/iMessage hybrid style.

import 'package:flutter/material.dart';

import '../../models/message_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../utils/mock_data.dart';
import '../common/banja_avatar.dart';

class ChatListTile extends StatelessWidget {
  const ChatListTile({
    super.key,
    required this.chat,
    required this.onTap,
  });

  final Chat chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<BanjaThemeExtension>()!;
    final isDark = theme.brightness == Brightness.dark;

    final other = chat.otherUser(currentUser.id);
    final displayUser = other ??
        BanjaUser(
          id: chat.id,
          name: chat.groupName ?? 'Group',
          phoneNumber: '',
          isOnline: false,
        );

    final lastMsg = chat.lastMessage;
    final hasUnread = chat.unreadCount > 0;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                BanjaAvatar(user: displayUser, radius: 28),
                if (chat.isPinned)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: ext.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.push_pin_rounded,
                        size: 10,
                        color: ext.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + time
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.displayName(currentUser.id),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: hasUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isDark
                                ? BanjaColors.textPrimaryDark
                                : BanjaColors.textPrimaryLight,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (lastMsg != null)
                        Text(
                          BanjaDateUtils.chatListTime(lastMsg.timestamp),
                          style: TextStyle(
                            fontSize: 12,
                            color: hasUnread
                                ? BanjaColors.accent
                                : ext.textSecondary,
                            fontWeight: hasUnread
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 3),

                  // Last message + unread badge
                  Row(
                    children: [
                      Expanded(
                        child: _LastMessagePreview(
                          chat: chat,
                          ext: ext,
                          hasUnread: hasUnread,
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: const BoxDecoration(
                            color: BanjaColors.accent,
                            borderRadius:
                                BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Text(
                            chat.unreadCount > 99
                                ? '99+'
                                : '${chat.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else if (chat.isMuted)
                        Icon(Icons.volume_off_rounded,
                            size: 14, color: ext.textSecondary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LastMessagePreview extends StatelessWidget {
  const _LastMessagePreview({
    required this.chat,
    required this.ext,
    required this.hasUnread,
  });
  final Chat chat;
  final BanjaThemeExtension ext;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    final msg = chat.lastMessage;
    if (msg == null) {
      return Text('No messages yet',
          style: TextStyle(fontSize: 14, color: ext.textSecondary));
    }

    final isMe = msg.senderId == currentUser.id;
    String preview;

    if (msg.isDeleted) {
      preview = 'Message deleted';
    } else {
      switch (msg.type) {
        case MessageType.image:
          preview = '📷 Photo';
          break;
        case MessageType.file:
          preview = '📎 ${msg.fileName ?? 'File'}';
          break;
        case MessageType.audio:
          preview = '🎤 Voice message';
          break;
        default:
          preview = msg.text;
      }
    }

    // In group chats prefix the sender name
    if (chat.type == ChatType.group && !isMe) {
      preview = '${msg.senderName.split(' ')[0]}: $preview';
    } else if (isMe) {
      preview = 'You: $preview';
    }

    return Text(
      preview,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 14,
        color: hasUnread ? ext.receivedBubbleText : ext.textSecondary,
        fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
      ),
    );
  }
}