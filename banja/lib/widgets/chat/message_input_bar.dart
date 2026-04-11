// lib/widgets/chat/message_input_bar.dart
// Bottom input bar for typing, attaching images/files, and sending messages.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import '../../theme/app_theme.dart';

class MessageInputBar extends StatefulWidget {
  const MessageInputBar({
    super.key,
    required this.onSendText,
    required this.onSendImage,
    required this.onSendFile,
  });

  final void Function(String text) onSendText;
  final void Function(String path) onSendImage;
  final void Function(String name, int size) onSendFile;

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSendText(text);
    _controller.clear();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);
    if (xfile != null) widget.onSendImage(xfile.path);
  }


  Future<void> _pickFile() async {
  try {
    final result = await FilePicker.pickFiles(
      type: FileType.any,           // or FileType.media, FileType.image, etc.
      allowMultiple: false,         // change to true if you want multiple files
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;

      // You can access:
      // file.name     → file name
      // file.size     → file size in bytes
      // file.path     → full path (on mobile/desktop)
      // file.bytes    → bytes if you picked with bytes

      widget.onSendFile(file.name, file.size ?? 0);
    }
  } catch (e) {
    print('Error picking file: $e');
    // You can show a snackbar here
  }
}

  // Future<void> _pickFile() async {
  //   final result = await FilePicker.platform.pickFiles();
  //   if (result != null && result.files.isNotEmpty) {
  //     final f = result.files.first;
  //     widget.onSendFile(f.name, f.size);
  //   }
  // }

  void _showAttachMenu(BuildContext context) {
    final ext = Theme.of(context).extension<BanjaThemeExtension>()!;
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _pickImage();
            },
            child: const Text('Photo & Video Library'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _pickFile();
            },
            child: const Text('Document'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<BanjaThemeExtension>()!;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: BoxDecoration(
        color: isDark ? BanjaColors.surfaceDark : BanjaColors.backgroundLight,
        border: Border(
          top: BorderSide(color: ext.divider, width: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Attach button
          IconButton(
            onPressed: () => _showAttachMenu(context),
            icon: Icon(
              CupertinoIcons.add_circled_solid,
              color: BanjaColors.accent,
              size: 30,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          const SizedBox(width: 6),

          // Text input
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: isDark
                    ? BanjaColors.cardDark
                    : BanjaColors.surfaceLight,
                borderRadius: BorderRadius.circular(22),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark
                      ? BanjaColors.textPrimaryDark
                      : BanjaColors.textPrimaryLight,
                ),
                decoration: InputDecoration(
                  hintText: 'Andika ujumbe…',
                  hintStyle: TextStyle(
                    color: ext.textSecondary,
                    fontSize: 16,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Send / mic button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: _hasText
                ? GestureDetector(
                    key: const ValueKey('send'),
                    onTap: _send,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: BanjaColors.sentBubble,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        CupertinoIcons.arrow_up,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  )
                : GestureDetector(
                    key: const ValueKey('mic'),
                    onTap: () {
                      // TODO: voice messages in v2
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Voice messages coming soon 🎤'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: BanjaColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        CupertinoIcons.mic_fill,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}