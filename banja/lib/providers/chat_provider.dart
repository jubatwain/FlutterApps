// lib/providers/chat_provider.dart
// Banja state management using Provider.
// Replace the mock operations with Firebase calls when ready.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/message_model.dart';
import '../utils/mock_data.dart';

const _uuid = Uuid();

class ChatProvider extends ChangeNotifier {
  ChatProvider() {
    _chats = buildMockChats();
    _startTypingSimulation();
  }

  // ── State ──────────────────────────────────────────────────────────────────
  late List<Chat> _chats;
  final Map<String, bool> _typingState = {}; // chatId → isTyping
  Timer? _typingTimer;
  bool _isDarkMode = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  List<Chat> get chats => List.unmodifiable(_chats);
  bool get isDarkMode => _isDarkMode;

  bool isTyping(String chatId) => _typingState[chatId] ?? false;

  Chat? getChat(String chatId) {
    try {
      return _chats.firstWhere((c) => c.id == chatId);
    } catch (_) {
      return null;
    }
  }

  int get totalUnread =>
      _chats.fold(0, (sum, c) => sum + c.unreadCount);

  // ── Theme toggle ──────────────────────────────────────────────────────────
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // ── Sending messages ──────────────────────────────────────────────────────

  /// Send a text message into a chat
  void sendMessage(String chatId, String text) {
    if (text.trim().isEmpty) return;

    final chat = getChat(chatId);
    if (chat == null) return;

    final msg = Message(
      id: _uuid.v4(),
      senderId: currentUser.id,
      senderName: currentUser.name,
      text: text.trim(),
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    chat.messages.add(msg);
    chat.unreadCount = 0;
    notifyListeners();

    // Simulate delivery → read progression
    _simulateDelivery(chatId, msg.id);
  }

  /// Send an image message
  void sendImageMessage(String chatId, String localPath) {
    final chat = getChat(chatId);
    if (chat == null) return;

    final msg = Message(
      id: _uuid.v4(),
      senderId: currentUser.id,
      senderName: currentUser.name,
      text: '',
      timestamp: DateTime.now(),
      type: MessageType.image,
      mediaUrl: localPath,
      status: MessageStatus.sending,
    );

    chat.messages.add(msg);
    notifyListeners();
    _simulateDelivery(chatId, msg.id);
  }

  /// Send a file message
  void sendFileMessage(String chatId, String fileName, int fileSize) {
    final chat = getChat(chatId);
    if (chat == null) return;

    final msg = Message(
      id: _uuid.v4(),
      senderId: currentUser.id,
      senderName: currentUser.name,
      text: '',
      timestamp: DateTime.now(),
      type: MessageType.file,
      fileName: fileName,
      fileSize: fileSize,
      status: MessageStatus.sending,
    );

    chat.messages.add(msg);
    notifyListeners();
    _simulateDelivery(chatId, msg.id);
  }

  // ── Reactions ─────────────────────────────────────────────────────────────

  void toggleReaction(String chatId, String messageId, String emoji) {
    final chat = getChat(chatId);
    if (chat == null) return;

    final msgIndex = chat.messages.indexWhere((m) => m.id == messageId);
    if (msgIndex == -1) return;

    final msg = chat.messages[msgIndex];
    final existing = msg.reactions.indexWhere(
        (r) => r.userId == currentUser.id && r.emoji == emoji);

    if (existing != -1) {
      // Remove reaction (toggle off)
      msg.reactions = List.from(msg.reactions)..removeAt(existing);
    } else {
      // Remove any prior reaction from me, then add new one
      final filtered =
          msg.reactions.where((r) => r.userId != currentUser.id).toList();
      filtered
          .add(Reaction(emoji: emoji, userId: currentUser.id, userName: 'You'));
      msg.reactions = filtered;
    }

    chat.messages[msgIndex] = msg;
    notifyListeners();
  }

  // ── Delete message ────────────────────────────────────────────────────────

  void deleteMessage(String chatId, String messageId) {
    final chat = getChat(chatId);
    if (chat == null) return;

    final idx = chat.messages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;

    chat.messages[idx] = chat.messages[idx].copyWith(
      type: MessageType.deleted,
      text: 'This message was deleted',
    );
    notifyListeners();
  }

  // ── Mark chat as read ─────────────────────────────────────────────────────

  void markAsRead(String chatId) {
    final chat = getChat(chatId);
    if (chat == null) return;
    chat.unreadCount = 0;
    notifyListeners();
  }

  // ── Pin / mute ────────────────────────────────────────────────────────────

  void togglePin(String chatId) {
    final chat = getChat(chatId);
    if (chat == null) return;
    chat.isPinned = !chat.isPinned;
    // Re-sort: pinned chats first
    _chats.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      final aTime = a.lastMessage?.timestamp ?? DateTime(0);
      final bTime = b.lastMessage?.timestamp ?? DateTime(0);
      return bTime.compareTo(aTime);
    });
    notifyListeners();
  }

  void toggleMute(String chatId) {
    final chat = getChat(chatId);
    if (chat == null) return;
    chat.isMuted = !chat.isMuted;
    notifyListeners();
  }

  // ── Simulation helpers (remove when Firebase is connected) ────────────────

  void _simulateDelivery(String chatId, String messageId) {
    // sent → delivered after 0.8 s
    Timer(const Duration(milliseconds: 800), () {
      _updateStatus(chatId, messageId, MessageStatus.sent);
      Timer(const Duration(milliseconds: 600), () {
        _updateStatus(chatId, messageId, MessageStatus.delivered,
            deliveredAt: DateTime.now());
        // read after 2 s
        Timer(const Duration(seconds: 2), () {
          _updateStatus(chatId, messageId, MessageStatus.read,
              readAt: DateTime.now());
        });
      });
    });
  }

  void _updateStatus(
    String chatId,
    String messageId,
    MessageStatus status, {
    DateTime? deliveredAt,
    DateTime? readAt,
  }) {
    final chat = getChat(chatId);
    if (chat == null) return;
    final idx = chat.messages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;
    chat.messages[idx] = chat.messages[idx]
        .copyWith(status: status, deliveredAt: deliveredAt, readAt: readAt);
    notifyListeners();
  }

  /// Simulate the other person typing for demo purposes
  void _startTypingSimulation() {
    _typingTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (_chats.isEmpty) return;
      final chat = _chats[0]; // simulate for first chat
      _typingState[chat.id] = true;
      notifyListeners();
      Timer(const Duration(seconds: 3), () {
        _typingState[chat.id] = false;
        notifyListeners();
      });
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }
}