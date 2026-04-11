// lib/widgets/chat/message_bubble.dart
// iMessage-style message bubble with reactions, status ticks, image/file support.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/message_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public widget
// ─────────────────────────────────────────────────────────────────────────────

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.showSenderName,
    required this.onReact,
    required this.onDelete,
    this.isNewMessage = false,
  });

  final Message message;
  final bool isMe;
  final bool showSenderName; // shown in group chats
  final bool isNewMessage;
  final void Function(String emoji) onReact;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<BanjaThemeExtension>()!;

    Widget bubble = GestureDetector(
      onLongPress: () => _showContextMenu(context),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Sender name (group chats)
          if (showSenderName && !isMe) ...[
            Padding(
              padding: const EdgeInsets.only(left: 14, bottom: 2),
              child: Text(
                message.senderName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BanjaColors.accent,
                ),
              ),
            ),
          ],

          // The bubble itself
          Row(
            mainAxisAlignment:
                isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) const SizedBox(width: 4),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  child: _BubbleBody(
                    message: message,
                    isMe: isMe,
                    ext: ext,
                  ),
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                _StatusTick(status: message.status),
              ],
            ],
          ),

          // Reactions row
          if (message.reactions.isNotEmpty)
            _ReactionsRow(
              reactions: message.reactionCounts,
              isMe: isMe,
              reactionBg: ext.reactionBg,
            ),

          // Timestamp
          Padding(
            padding: EdgeInsets.only(
              left: isMe ? 0 : 14,
              right: isMe ? 6 : 0,
              top: 2,
            ),
            child: Text(
              _buildTimestamp(),
              style: TextStyle(
                fontSize: 10,
                color: ext.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );

    // Animate only newly sent messages
    if (isNewMessage) {
      bubble = bubble
          .animate()
          .slideY(begin: 0.3, end: 0, duration: 250.ms, curve: Curves.easeOut)
          .fadeIn(duration: 200.ms);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: bubble,
    );
  }

  String _buildTimestamp() {
    final base = BanjaDateUtils.bubbleTime(message.timestamp);
    if (!isMe) return base;
    if (message.readAt != null) {
      return '$base · Read ${BanjaDateUtils.bubbleTime(message.readAt!)}';
    }
    if (message.deliveredAt != null) {
      return '$base · Delivered';
    }
    return base;
  }

  void _showContextMenu(BuildContext context) {
    const emojis = ['❤️', '😂', '👍', '😮', '😢', '🔥'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReactionSheet(
        emojis: emojis,
        onReact: onReact,
        onDelete: onDelete,
        isMe: isMe,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bubble body
// ─────────────────────────────────────────────────────────────────────────────

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({
    required this.message,
    required this.isMe,
    required this.ext,
  });

  final Message message;
  final bool isMe;
  final BanjaThemeExtension ext;

  Color get _bgColor =>
      isMe ? BanjaColors.sentBubble : ext.receivedBubble;
  Color get _textColor =>
      isMe ? BanjaColors.sentBubbleText : ext.receivedBubbleText;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubbleTailPainter(isMe: isMe, color: _bgColor),
      child: Container(
        margin: EdgeInsets.only(
          left: isMe ? 0 : 6,
          right: isMe ? 6 : 0,
        ),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: isMe
                ? const Radius.circular(18)
                : const Radius.circular(4),
            bottomRight: isMe
                ? const Radius.circular(4)
                : const Radius.circular(18),
          ),
        ),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (message.isDeleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block_rounded,
                size: 14, color: _textColor.withOpacity(0.5)),
            const SizedBox(width: 6),
            Text(
              'This message was deleted',
              style: TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: _textColor.withOpacity(0.5)),
            ),
          ],
        ),
      );
    }

    switch (message.type) {
      case MessageType.image:
        return _ImageBubble(
            mediaUrl: message.mediaUrl!, textColor: _textColor);
      case MessageType.file:
        return _FileBubble(
          fileName: message.fileName ?? 'File',
          fileSize: message.fileSize ?? 0,
          textColor: _textColor,
          bgColor: _bgColor,
        );
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            message.text,
            style: TextStyle(
              fontSize: 16,
              color: _textColor,
              height: 1.3,
            ),
          ),
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image bubble
// ─────────────────────────────────────────────────────────────────────────────

class _ImageBubble extends StatelessWidget {
  const _ImageBubble({required this.mediaUrl, required this.textColor});
  final String mediaUrl;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    Widget img;

    if (mediaUrl.startsWith('http')) {
      img = Image.network(
        mediaUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      final f = File(mediaUrl);
      img = f.existsSync()
          ? Image.file(f, fit: BoxFit.cover)
          : _placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 220,
        height: 180,
        child: img,
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 220,
        height: 180,
        color: Colors.grey.shade300,
        child: const Center(child: Icon(Icons.broken_image_rounded)),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// File bubble
// ─────────────────────────────────────────────────────────────────────────────

class _FileBubble extends StatelessWidget {
  const _FileBubble({
    required this.fileName,
    required this.fileSize,
    required this.textColor,
    required this.bgColor,
  });
  final String fileName;
  final int fileSize;
  final Color textColor;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: textColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.insert_drive_file_rounded,
                color: textColor, size: 24),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
                const SizedBox(height: 2),
                Text(
                  BanjaDateUtils.fileSize(fileSize),
                  style:
                      TextStyle(fontSize: 12, color: textColor.withOpacity(0.7)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status ticks
// ─────────────────────────────────────────────────────────────────────────────

class _StatusTick extends StatelessWidget {
  const _StatusTick({required this.status});
  final MessageStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: BanjaColors.tickGrey,
          ),
        );
      case MessageStatus.sent:
        return const Icon(Icons.check_rounded,
            size: 14, color: BanjaColors.tickGrey);
      case MessageStatus.delivered:
        return const _DoubleCheck(color: BanjaColors.tickGrey);
      case MessageStatus.read:
        return const _DoubleCheck(color: BanjaColors.tickBlue);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline_rounded,
            size: 14, color: Colors.red);
    }
  }
}

class _DoubleCheck extends StatelessWidget {
  const _DoubleCheck({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 14,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: Icon(Icons.check_rounded, size: 14, color: color),
          ),
          Positioned(
            left: 5,
            child: Icon(Icons.check_rounded, size: 14, color: color),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reactions row
// ─────────────────────────────────────────────────────────────────────────────

class _ReactionsRow extends StatelessWidget {
  const _ReactionsRow({
    required this.reactions,
    required this.isMe,
    required this.reactionBg,
  });

  final Map<String, int> reactions;
  final bool isMe;
  final Color reactionBg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: isMe ? 0 : 14,
        right: isMe ? 14 : 0,
        top: 4,
      ),
      child: Wrap(
        spacing: 4,
        children: reactions.entries.map((e) {
          return Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: reactionBg,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(e.key, style: const TextStyle(fontSize: 13)),
                if (e.value > 1) ...[
                  const SizedBox(width: 2),
                  Text(
                    '${e.value}',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ]
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reaction bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _ReactionSheet extends StatelessWidget {
  const _ReactionSheet({
    required this.emojis,
    required this.onReact,
    required this.onDelete,
    required this.isMe,
  });

  final List<String> emojis;
  final void Function(String) onReact;
  final VoidCallback onDelete;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<BanjaThemeExtension>()!;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Emoji picker row
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: emojis
                  .map((e) => GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          onReact(e);
                        },
                        child: Text(e,
                            style: const TextStyle(fontSize: 30))
                            .animate()
                            .scale(
                              begin: const Offset(0.6, 0.6),
                              end: const Offset(1, 1),
                              duration: 200.ms,
                              curve: Curves.elasticOut,
                            ),
                      ))
                  .toList(),
            ),
          ),

          Divider(height: 1, color: ext.divider),

          // Actions
          if (isMe)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: Colors.red),
              title: const Text('Delete message',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),

          ListTile(
            leading: Icon(Icons.copy_rounded, color: ext.textSecondary),
            title: const Text('Copy'),
            onTap: () => Navigator.pop(context),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom painter for iOS-style bubble tail
// ─────────────────────────────────────────────────────────────────────────────

class _BubbleTailPainter extends CustomPainter {
  _BubbleTailPainter({required this.isMe, required this.color});

  final bool isMe;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();

    if (isMe) {
      // Right-side tail
      path.moveTo(size.width - 6, size.height - 8);
      path.quadraticBezierTo(
          size.width + 2, size.height - 4, size.width + 2, size.height);
      path.quadraticBezierTo(
          size.width, size.height - 2, size.width - 8, size.height - 6);
    } else {
      // Left-side tail
      path.moveTo(6, size.height - 8);
      path.quadraticBezierTo(-2, size.height - 4, -2, size.height);
      path.quadraticBezierTo(0, size.height - 2, 8, size.height - 6);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BubbleTailPainter old) =>
      old.isMe != isMe || old.color != color;
}