// lib/utils/date_utils.dart
// Banja date/time helpers

import 'package:intl/intl.dart';

class BanjaDateUtils {
  BanjaDateUtils._();

  /// Short timestamp for chat list rows  (e.g. "2:45 PM", "Yesterday", "Mon")
  static String chatListTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(msgDay).inDays;

    if (diff == 0) return DateFormat('h:mm a').format(dt);
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat('EEE').format(dt); // Mon, Tue …
    return DateFormat('d/M/yy').format(dt);
  }

  /// Full time inside a chat bubble (e.g. "2:45 PM")
  static String bubbleTime(DateTime dt) => DateFormat('h:mm a').format(dt);

  /// Full date separator (e.g. "Monday, 7 April")
  static String dateSeparator(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(msgDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEEE, d MMMM').format(dt);
  }

  /// Last seen string (e.g. "last seen 5 minutes ago")
  static String lastSeen(DateTime? dt) {
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('d MMM').format(dt);
  }

  /// Whether two dates fall on different calendar days
  static bool isDifferentDay(DateTime a, DateTime b) {
    return a.year != b.year || a.month != b.month || a.day != b.day;
  }

  /// Human-readable file size
  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }
}