// lib/utils/mock_data.dart
// Realistic Kenyan mock data for Banja UI development
// Replace with Firebase calls later.

import 'package:uuid/uuid.dart';
import '../models/message_model.dart';

const _uuid = Uuid();

// ─────────────────────────────────────────────────────────────────────────────
// Current logged-in user (replace with Firebase Auth user later)
// ─────────────────────────────────────────────────────────────────────────────

final BanjaUser currentUser = BanjaUser(
  id: 'me',
  name: 'You',
  phoneNumber: '+254712000000',
  isOnline: true,
);

// ─────────────────────────────────────────────────────────────────────────────
// Contacts
// ─────────────────────────────────────────────────────────────────────────────

final List<BanjaUser> mockContacts = [
  BanjaUser(
    id: 'u1',
    name: 'Amara Njoroge',
    phoneNumber: '+254711111111',
    isOnline: true,
    bio: 'Nairobi 🦁 | Dev | Coffee addict',
  ),
  BanjaUser(
    id: 'u2',
    name: 'Brian Ochieng',
    phoneNumber: '+254722222222',
    isOnline: false,
    lastSeen: DateTime.now().subtract(const Duration(minutes: 23)),
    bio: 'Kisumu vibes 🌊',
  ),
  BanjaUser(
    id: 'u3',
    name: 'Ciku Wangari',
    phoneNumber: '+254733333333',
    isOnline: true,
    bio: 'Mama wa code 💻',
  ),
  BanjaUser(
    id: 'u4',
    name: 'Dennis Mutua',
    phoneNumber: '+254744444444',
    isOnline: false,
    lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
    bio: 'Mombasa coast crew 🏖️',
  ),
  BanjaUser(
    id: 'u5',
    name: 'Esther Akinyi',
    phoneNumber: '+254755555555',
    isOnline: true,
    bio: 'Designer. Nairobi.',
  ),
  BanjaUser(
    id: 'u6',
    name: 'Farida Hassan',
    phoneNumber: '+254766666666',
    isOnline: false,
    lastSeen: DateTime.now().subtract(const Duration(days: 1)),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Helper: build a conversation
// ─────────────────────────────────────────────────────────────────────────────

Message _msg({
  required String senderId,
  required String senderName,
  required String text,
  int minutesAgo = 0,
  MessageStatus status = MessageStatus.read,
  MessageType type = MessageType.text,
  String? mediaUrl,
  List<Reaction> reactions = const [],
}) =>
    Message(
      id: _uuid.v4(),
      senderId: senderId,
      senderName: senderName,
      text: text,
      timestamp: DateTime.now().subtract(Duration(minutes: minutesAgo)),
      status: status,
      type: type,
      mediaUrl: mediaUrl,
      reactions: reactions,
      deliveredAt: minutesAgo > 0
          ? DateTime.now().subtract(Duration(minutes: minutesAgo - 1))
          : null,
      readAt: status == MessageStatus.read
          ? DateTime.now().subtract(Duration(minutes: minutesAgo))
          : null,
    );

// ─────────────────────────────────────────────────────────────────────────────
// Mock chat list
// ─────────────────────────────────────────────────────────────────────────────

List<Chat> buildMockChats() {
  final amara = mockContacts[0];
  final brian = mockContacts[1];
  final ciku = mockContacts[2];
  final dennis = mockContacts[3];
  final esther = mockContacts[4];

  // ── Chat with Amara ────────────────────────────────────────────────────────
  final amaraChat = Chat(
    id: 'chat_amara',
    type: ChatType.oneOnOne,
    participants: [currentUser, amara],
    unreadCount: 0,
    messages: [
      _msg(
          senderId: amara.id,
          senderName: amara.name,
          text: 'Sasa! Umefika office?',
          minutesAgo: 62),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Ndio bro, niko hapa. Traffic ilikuwa mob!',
          minutesAgo: 60),
      _msg(
          senderId: amara.id,
          senderName: amara.name,
          text: 'Haha Nairobi traffic ni stress tu 😂',
          minutesAgo: 59,
          reactions: [
            Reaction(emoji: '😂', userId: 'me', userName: 'You')
          ]),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Ukweli. Btw, stand-up ni saa ngapi?',
          minutesAgo: 58),
      _msg(
          senderId: amara.id,
          senderName: amara.name,
          text: 'Saa tatu asubuhi – 9am. Usikawia!',
          minutesAgo: 57),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Roger that 👍',
          minutesAgo: 2,
          status: MessageStatus.read),
    ],
  );

  // ── Chat with Brian ────────────────────────────────────────────────────────
  final brianChat = Chat(
    id: 'chat_brian',
    type: ChatType.oneOnOne,
    participants: [currentUser, brian],
    unreadCount: 2,
    messages: [
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Bro, umeskia kuhusu ile new spot CBD?',
          minutesAgo: 180),
      _msg(
          senderId: brian.id,
          senderName: brian.name,
          text: 'Which one? Kuna mingi siku hizi',
          minutesAgo: 175),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Ile karibu na Kencom – wanauza nyama choma bests 🔥',
          minutesAgo: 170,
          status: MessageStatus.delivered),
      _msg(
          senderId: brian.id,
          senderName: brian.name,
          text: 'Wah sawa, tuende Friday?',
          minutesAgo: 10),
      _msg(
          senderId: brian.id,
          senderName: brian.name,
          text: 'Naomba pia wengine waje',
          minutesAgo: 9),
    ],
  );

  // ── Chat with Ciku ─────────────────────────────────────────────────────────
  final cikuChat = Chat(
    id: 'chat_ciku',
    type: ChatType.oneOnOne,
    participants: [currentUser, ciku],
    unreadCount: 0,
    messages: [
      _msg(
          senderId: ciku.id,
          senderName: ciku.name,
          text: 'Hiyo PR yako iko sawa. Merged! 🎉',
          minutesAgo: 30),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Asante sana Ciku! Ulikuwa ukangoja muda 😅',
          minutesAgo: 28),
      _msg(
          senderId: ciku.id,
          senderName: ciku.name,
          text: 'No worries. Next sprint tunashughulikia auth flow.',
          minutesAgo: 25),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Sawa kabisa. Nitaanza na login screen',
          minutesAgo: 5,
          status: MessageStatus.read),
    ],
  );

  // ── Group chat ─────────────────────────────────────────────────────────────
  final groupChat = Chat(
    id: 'chat_squad',
    type: ChatType.group,
    groupName: 'Banja Dev Squad 🦁',
    participants: [currentUser, amara, brian, ciku, dennis],
    unreadCount: 5,
    messages: [
      _msg(
          senderId: amara.id,
          senderName: amara.name,
          text: 'Habari wote! Kesho na Sprint review – msikat!',
          minutesAgo: 90),
      _msg(
          senderId: brian.id,
          senderName: brian.name,
          text: 'Niko tayari 💪',
          minutesAgo: 88),
      _msg(
          senderId: ciku.id,
          senderName: ciku.name,
          text: 'Mimi pia. Nimemaliza backend yote.',
          minutesAgo: 85,
          reactions: [
            Reaction(emoji: '🔥', userId: amara.id, userName: amara.name),
            Reaction(emoji: '🔥', userId: 'me', userName: 'You'),
          ]),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Sawa! Nitaonyesha demo ya chat UI 👀',
          minutesAgo: 80),
      _msg(
          senderId: dennis.id,
          senderName: dennis.name,
          text: 'Mombasa represent! Niko on 🐊',
          minutesAgo: 20),
      _msg(
          senderId: amara.id,
          senderName: amara.name,
          text: 'Let\'s ship it people! 🚀',
          minutesAgo: 5),
    ],
  );

  // ── Chat with Esther ───────────────────────────────────────────────────────
  final estherChat = Chat(
    id: 'chat_esther',
    type: ChatType.oneOnOne,
    participants: [currentUser, esther],
    unreadCount: 0,
    messages: [
      _msg(
          senderId: esther.id,
          senderName: esther.name,
          text: 'Nimekusamia design brief kwa email',
          minutesAgo: 300),
      _msg(
          senderId: 'me',
          senderName: 'You',
          text: 'Asante, nitaangalia na niambie',
          minutesAgo: 290),
      _msg(
          senderId: esther.id,
          senderName: esther.name,
          text: 'Sawa, no rush 😊',
          minutesAgo: 285,
          status: MessageStatus.read),
    ],
  );

  return [amaraChat, groupChat, brianChat, cikuChat, estherChat];
}