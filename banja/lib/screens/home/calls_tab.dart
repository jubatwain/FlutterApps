// lib/screens/home/calls_tab.dart
// Calls tab – placeholder UI for v1. Voice/video calls in v2.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/mock_data.dart';
import '../../widgets/common/banja_avatar.dart';

class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  // Mock recent calls
  static final _mockCalls = [
    _CallEntry(user: mockContacts[0], type: _CallType.incoming, missed: false,
        time: DateTime.now().subtract(const Duration(hours: 1))),
    _CallEntry(user: mockContacts[1], type: _CallType.outgoing, missed: false,
        time: DateTime.now().subtract(const Duration(hours: 3))),
    _CallEntry(user: mockContacts[2], type: _CallType.incoming, missed: true,
        time: DateTime.now().subtract(const Duration(hours: 5))),
    _CallEntry(user: mockContacts[3], type: _CallType.outgoing, missed: false,
        time: DateTime.now().subtract(const Duration(days: 1))),
    _CallEntry(user: mockContacts[4], type: _CallType.incoming, missed: true,
        time: DateTime.now().subtract(const Duration(days: 2))),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<BanjaThemeExtension>()!;

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _mockCalls.length,
      separatorBuilder: (_, __) =>
          Padding(
            padding: const EdgeInsets.only(left: 72),
            child: Divider(height: 0.5, color: ext.divider),
          ),
      itemBuilder: (context, i) {
        final call = _mockCalls[i];
        return ListTile(
          leading: BanjaAvatar(user: call.user, radius: 24),
          title: Text(
            call.user.name,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: call.missed ? Colors.red : null,
            ),
          ),
          subtitle: Row(
            children: [
              Icon(
                call.type == _CallType.incoming
                    ? CupertinoIcons.phone_arrow_down_left
                    : CupertinoIcons.phone_arrow_up_right,
                size: 13,
                color: call.missed
                    ? Colors.red
                    : ext.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                _timeLabel(call.time),
                style: TextStyle(fontSize: 13, color: ext.textSecondary),
              ),
            ],
          ),
          trailing: Icon(
            CupertinoIcons.phone_fill,
            color: BanjaColors.sentBubble,
            size: 22,
          ),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Calling ${call.user.name}… 📞'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        );
      },
    );
  }

  String _timeLabel(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

enum _CallType { incoming, outgoing }

class _CallEntry {
  const _CallEntry({
    required this.user,
    required this.type,
    required this.missed,
    required this.time,
  });
  final dynamic user;
  final _CallType type;
  final bool missed;
  final DateTime time;
}