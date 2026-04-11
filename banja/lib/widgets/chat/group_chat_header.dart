// lib/widgets/chat/group_chat_header.dart
import 'package:flutter/material.dart';
import '../common/banja_avatar.dart';
import '../../models/message_model.dart';

class GroupChatHeader extends StatelessWidget {
  final String groupName;
  final List<BanjaUser> members;
  final int onlineCount;

  const GroupChatHeader({
    super.key,
    required this.groupName,
    required this.members,
    this.onlineCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Overlapping Member Avatars
        SizedBox(
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: List.generate(
              members.length > 4 ? 4 : members.length,
              (index) {
                return Positioned(
                  left: index * 28.0,
                  child: BanjaAvatar(
                    user: members[index],
                    radius: 22,
                    showOnlineIndicator: true,
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Group Name (Centered)
        Text(
          groupName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),

        // Members online
        Text(
          '$onlineCount members online',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}