// lib/screens/chat/chat_screen.dart
// Full chat screen: message list, typing indicator, input bar, app bar.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/message_model.dart';
import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../utils/mock_data.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/chat/message_input_bar.dart';
import '../../widgets/chat/typing_indicator.dart';
import '../../widgets/common/banja_avatar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.chatId});

  final String chatId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();
  // Track newly sent message id to animate it
  String? _newMessageId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().markAsRead(widget.chatId);
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = false}) {
    if (!_scrollController.hasClients) return;
    if (animate) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(
          _scrollController.position.maxScrollExtent);
    }
  }

  void _onSendText(String text) {
    final provider = context.read<ChatProvider>();
    provider.sendMessage(widget.chatId, text);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToBottom(animate: true));
  }

  void _onSendImage(String path) {
    context.read<ChatProvider>().sendImageMessage(widget.chatId, path);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToBottom(animate: true));
  }

  void _onSendFile(String name, int size) {
    context.read<ChatProvider>().sendFileMessage(widget.chatId, name, size);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToBottom(animate: true));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<ChatProvider>(
      builder: (context, provider, _) {
        final chat = provider.getChat(widget.chatId);
        if (chat == null) {
          return const Scaffold(
              body: Center(child: Text('Chat not found')));
        }

        final other = chat.otherUser(currentUser.id);
        final isTyping = provider.isTyping(widget.chatId);

        return Scaffold(
          backgroundColor: isDark
              ? BanjaColors.backgroundDark
              : BanjaColors.backgroundLight,
          appBar: _buildAppBar(context, chat, other, isDark),
          body: Column(
            children: [
              // Message list
              Expanded(
                child: _MessageList(
                  chat: chat,
                  scrollController: _scrollController,
                  isTyping: isTyping,
                  typingName: other?.name.split(' ')[0] ?? 'Someone',
                  newMessageId: _newMessageId,
                  onReact: (msgId, emoji) =>
                      provider.toggleReaction(widget.chatId, msgId, emoji),
                  onDelete: (msgId) =>
                      provider.deleteMessage(widget.chatId, msgId),
                ),
              ),

              // Input bar
              MessageInputBar(
                onSendText: _onSendText,
                onSendImage: _onSendImage,
                onSendFile: _onSendFile,
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    Chat chat,
    BanjaUser? other,
    bool isDark,
  ) {
    final ext = Theme.of(context).extension<BanjaThemeExtension>()!;

    return AppBar(
      leading: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.pop(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(CupertinoIcons.back, color: BanjaColors.sentBubble),
          ],
        ),
      ),
      titleSpacing: 0,
      title: GestureDetector(
        onTap: () {
          // TODO: navigate to profile/group info screen
        },
        child: Row(
          children: [
            if (other != null)
              BanjaAvatar(user: other, radius: 18)
            else
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: BanjaColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.group_rounded,
                    color: Colors.white, size: 20),
              ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chat.displayName(currentUser.id),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? BanjaColors.textPrimaryDark
                        : BanjaColors.textPrimaryLight,
                    letterSpacing: -0.3,
                  ),
                ),
                if (other != null)
                  Text(
                    other.isOnline
                        ? 'Online'
                        : other.lastSeen != null
                            ? 'last seen ${BanjaDateUtils.lastSeen(other.lastSeen)}'
                            : '',
                    style: TextStyle(
                      fontSize: 12,
                      color: other.isOnline
                          ? BanjaColors.online
                          : ext.textSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(CupertinoIcons.video_camera_solid,
              color: BanjaColors.sentBubble),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(CupertinoIcons.phone_solid,
              color: BanjaColors.sentBubble),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Message list
// ─────────────────────────────────────────────────────────────────────────────

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.chat,
    required this.scrollController,
    required this.isTyping,
    required this.typingName,
    required this.newMessageId,
    required this.onReact,
    required this.onDelete,
  });

  final Chat chat;
  final ScrollController scrollController;
  final bool isTyping;
  final String typingName;
  final String? newMessageId;
  final void Function(String msgId, String emoji) onReact;
  final void Function(String msgId) onDelete;

  @override
  Widget build(BuildContext context) {
    final messages = chat.messages;

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: messages.length + (isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        // Typing indicator at the end
        if (index == messages.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TypingIndicator(name: typingName),
          );
        }

        final msg = messages[index];
        final isMe = msg.senderId == currentUser.id;

        // Date separator
        final showDateSep = index == 0 ||
            BanjaDateUtils.isDifferentDay(
                messages[index - 1].timestamp, msg.timestamp);

        // In group chats, show sender name if prev message is from different user
        final showSenderName = chat.type == ChatType.group &&
            !isMe &&
            (index == 0 || messages[index - 1].senderId != msg.senderId);

        return Column(
          children: [
            if (showDateSep) _DateSeparator(date: msg.timestamp),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: MessageBubble(
                message: msg,
                isMe: isMe,
                showSenderName: showSenderName,
                isNewMessage: msg.id == newMessageId,
                onReact: (emoji) => onReact(msg.id, emoji),
                onDelete: () => onDelete(msg.id),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date separator
// ─────────────────────────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<BanjaThemeExtension>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: ext.divider, height: 1)),
          const SizedBox(width: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ext.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              BanjaDateUtils.dateSeparator(date),
              style: TextStyle(
                fontSize: 12,
                color: ext.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Divider(color: ext.divider, height: 1)),
        ],
      ),
    );
  }
}