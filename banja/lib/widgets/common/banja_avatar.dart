// lib/widgets/common/banja_avatar.dart
// Reusable avatar widget with optional online indicator and gradient fallback

import 'package:flutter/material.dart';
import '../../models/message_model.dart';
import '../../theme/app_theme.dart';

class BanjaAvatar extends StatelessWidget {
  const BanjaAvatar({
    super.key,
    required this.user,
    this.radius = 24,
    this.showOnlineIndicator = true,
  });

  final BanjaUser user;
  final double radius;
  final bool showOnlineIndicator;

  /// Deterministic gradient per user (based on name hash)
  static List<Color> _gradientFor(String name) {
    const gradients = [
      [Color(0xFF007AFF), Color(0xFF00C4FF)], // blue
      [Color(0xFF00C896), Color(0xFF00A87C)], // teal
      [Color(0xFFFF6B35), Color(0xFFFF9F1C)], // orange
      [Color(0xFFAF52DE), Color(0xFF6E40C9)], // purple
      [Color(0xFFFF2D55), Color(0xFFFF6B6B)], // red
      [Color(0xFF32D74B), Color(0xFF00A87C)], // green
    ];
    final idx = name.codeUnits.fold(0, (a, b) => a + b) % gradients.length;
    return gradients[idx].map((c) => c).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _gradientFor(user.name);

    Widget avatar;

    if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(user.avatarUrl!),
      );
    } else {
      // Gradient initials avatar
      avatar = Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Text(
            user.initials,
            style: TextStyle(
              color: Colors.white,
              fontSize: radius * 0.72,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
        ),
      );
    }

    if (!showOnlineIndicator || !user.isOnline) return avatar;

    // Wrap with online green dot
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.52,
            height: radius * 0.52,
            decoration: BoxDecoration(
              color: BanjaColors.online,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}