// lib/widgets/chat/typing_indicator.dart
// iOS-style animated typing indicator (three bouncing dots)

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';

class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<BanjaThemeExtension>()!;

    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Bubble with bouncing dots
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: ext.receivedBubble,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: ext.textSecondary,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(
                      onPlay: (c) => c.repeat(),
                    )
                    .moveY(
                      begin: 0,
                      end: -5,
                      duration: 400.ms,
                      delay: (i * 120).ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .moveY(
                      begin: -5,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeInOut,
                    );
              }),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$name is typing…',
            style: TextStyle(
              fontSize: 12,
              color: ext.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}