// lib/models/message_model.dart
// Core data models for Banja

import 'package:flutter/foundation.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────

enum MessageType { text, image, file, audio, video, deleted }

enum MessageStatus {
  sending,    // clock icon (uploading)
  sent,       // single grey tick
  delivered,  // double grey tick
  read,       // double blue tick
  failed,     // red X
}

enum ChatType { oneOnOne, group }

// ─────────────────────────────────────────────────────────────────────────────
// Reaction
// ─────────────────────────────────────────────────────────────────────────────

@immutable
class Reaction {
  const Reaction({
    required this.emoji,
    required this.userId,
    required this.userName,
  });

  final String emoji;
  final String userId;
  final String userName;

  Reaction copyWith({String? emoji, String? userId, String? userName}) =>
      Reaction(
        emoji: emoji ?? this.emoji,
        userId: userId ?? this.userId,
        userName: userName ?? this.userName,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Message
// ─────────────────────────────────────────────────────────────────────────────

class Message {
  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    this.mediaUrl,
    this.fileName,
    this.fileSize,
    this.reactions = const [],
    this.replyToId,
    this.replyPreview,
    this.deliveredAt,
    this.readAt,
  });

  final String id;
  final String senderId;
  final String senderName;
  String text;
  final DateTime timestamp;
  MessageType type;
  MessageStatus status;
  String? mediaUrl;
  String? fileName;
  int? fileSize; // bytes
  List<Reaction> reactions;
  String? replyToId;
  String? replyPreview;
  DateTime? deliveredAt;
  DateTime? readAt;

  bool get isDeleted => type == MessageType.deleted;

  /// Group reactions by emoji, returning a map of emoji → count
  Map<String, int> get reactionCounts {
    final map = <String, int>{};
    for (final r in reactions) {
      map[r.emoji] = (map[r.emoji] ?? 0) + 1;
    }
    return map;
  }

  Message copyWith({
    String? text,
    MessageType? type,
    MessageStatus? status,
    String? mediaUrl,
    List<Reaction>? reactions,
    DateTime? deliveredAt,
    DateTime? readAt,
  }) =>
      Message(
        id: id,
        senderId: senderId,
        senderName: senderName,
        text: text ?? this.text,
        timestamp: timestamp,
        type: type ?? this.type,
        status: status ?? this.status,
        mediaUrl: mediaUrl ?? this.mediaUrl,
        fileName: fileName,
        fileSize: fileSize,
        reactions: reactions ?? this.reactions,
        replyToId: replyToId,
        replyPreview: replyPreview,
        deliveredAt: deliveredAt ?? this.deliveredAt,
        readAt: readAt ?? this.readAt,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// User
// ─────────────────────────────────────────────────────────────────────────────

class BanjaUser {
  const BanjaUser({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.avatarUrl,
    this.bio,
    this.isOnline = false,
    this.lastSeen,
  });

  final String id;
  final String name;
  final String phoneNumber;
  final String? avatarUrl;
  final String? bio;
  final bool isOnline;
  final DateTime? lastSeen;

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  BanjaUser copyWith({
    String? name,
    String? avatarUrl,
    String? bio,
    bool? isOnline,
    DateTime? lastSeen,
  }) =>
      BanjaUser(
        id: id,
        name: name ?? this.name,
        phoneNumber: phoneNumber,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        bio: bio ?? this.bio,
        isOnline: isOnline ?? this.isOnline,
        lastSeen: lastSeen ?? this.lastSeen,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Chat (conversation)
// ─────────────────────────────────────────────────────────────────────────────

class Chat {
  Chat({
    required this.id,
    required this.type,
    required this.participants,
    required this.messages,
    this.groupName,
    this.groupAvatarUrl,
    this.isPinned = false,
    this.isMuted = false,
    this.unreadCount = 0,
  });

  final String id;
  final ChatType type;
  final List<BanjaUser> participants;
  List<Message> messages;
  String? groupName;
  String? groupAvatarUrl;
  bool isPinned;
  bool isMuted;
  int unreadCount;

  /// Returns the display name:
  /// – For 1:1 chats, the name of the other participant.
  /// – For group chats, the group name.
  String displayName(String currentUserId) {
    if (type == ChatType.group) return groupName ?? 'Group';
    final other =
        participants.firstWhere((u) => u.id != currentUserId,
            orElse: () => participants.first);
    return other.name;
  }

  /// Returns the other participant for 1:1 chats.
  BanjaUser? otherUser(String currentUserId) {
    if (type == ChatType.group) return null;
    return participants.firstWhere((u) => u.id != currentUserId,
        orElse: () => participants.first);
  }

  Message? get lastMessage =>
      messages.isNotEmpty ? messages.last : null;

  bool get hasMessages => messages.isNotEmpty;
}