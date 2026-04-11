// lib/theme/app_theme.dart
// Banja App Theme – iOS-inspired with vibrant Kenyan teal/green accent

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Brand colors for Banja
class BanjaColors {
  BanjaColors._();

  // ── Primary accent ──────────────────────────────────────────────────────────
  /// Vibrant teal – "Kenyan energy" accent used for sent bubbles, icons, CTAs
  static const Color accent = Color(0xFF00C896);
  static const Color accentDark = Color(0xFF00A87C);
  static const Color accentLight = Color(0xFFE0FBF4);

  // ── Sent bubble (right side) ─────────────────────────────────────────────
  static const Color sentBubble = Color(0xFF007AFF); // iMessage blue
  static const Color sentBubbleText = Color(0xFFFFFFFF);

  // ── Received bubble (left side) ─────────────────────────────────────────
  static const Color receivedBubbleLight = Color(0xFFE9E9EB);
  static const Color receivedBubbleDark = Color(0xFF2C2C2E);
  static const Color receivedBubbleTextLight = Color(0xFF000000);
  static const Color receivedBubbleTextDark = Color(0xFFFFFFFF);

  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceLight = Color(0xFFF2F2F7);
  static const Color surfaceDark = Color(0xFF1C1C1E);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF2C2C2E);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF000000);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryLight = Color(0xFF6E6E73);
  static const Color textSecondaryDark = Color(0xFF8E8E93);
  static const Color textTertiaryLight = Color(0xFFAEAEB2);
  static const Color textTertiaryDark = Color(0xFF636366);

  // ── Dividers & borders ───────────────────────────────────────────────────
  static const Color dividerLight = Color(0xFFC6C6C8);
  static const Color dividerDark = Color(0xFF38383A);

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color online = Color(0xFF34C759);   // green dot
  static const Color tickGrey = Color(0xFFAEAEB2);  // delivered
  static const Color tickBlue = Color(0xFF007AFF);  // read

  // ── Reaction pill ────────────────────────────────────────────────────────
  static const Color reactionBgLight = Color(0xFFFFFFFF);
  static const Color reactionBgDark = Color(0xFF3A3A3C);
}

/// Central theme factory
class BanjaTheme {
  BanjaTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: BanjaColors.backgroundLight,
      colorScheme: const ColorScheme.light(
        primary: BanjaColors.accent,
        secondary: BanjaColors.sentBubble,
        surface: BanjaColors.surfaceLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BanjaColors.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        iconTheme: IconThemeData(color: BanjaColors.sentBubble),
        titleTextStyle: TextStyle(
          color: BanjaColors.textPrimaryLight,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: BanjaColors.sentBubble,
        unselectedLabelColor: BanjaColors.textSecondaryLight,
        indicatorColor: BanjaColors.sentBubble,
      ),
      textTheme: _textTheme(BanjaColors.textPrimaryLight),
      dividerTheme: const DividerThemeData(
        color: BanjaColors.dividerLight,
        thickness: 0.5,
      ),
      inputDecorationTheme: _inputDecoration(false),
      extensions: const [BanjaThemeExtension.light()],
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: BanjaColors.backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: BanjaColors.accent,
        secondary: BanjaColors.sentBubble,
        surface: BanjaColors.surfaceDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BanjaColors.backgroundDark,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        iconTheme: IconThemeData(color: BanjaColors.sentBubble),
        titleTextStyle: TextStyle(
          color: BanjaColors.textPrimaryDark,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: BanjaColors.sentBubble,
        unselectedLabelColor: BanjaColors.textSecondaryDark,
        indicatorColor: BanjaColors.sentBubble,
      ),
      textTheme: _textTheme(BanjaColors.textPrimaryDark),
      dividerTheme: const DividerThemeData(
        color: BanjaColors.dividerDark,
        thickness: 0.5,
      ),
      inputDecorationTheme: _inputDecoration(true),
      extensions: const [BanjaThemeExtension.dark()],
    );
  }

  static TextTheme _textTheme(Color base) => TextTheme(
        displayLarge: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: base,
            letterSpacing: -0.5),
        displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: base,
            letterSpacing: -0.4),
        headlineLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: base,
            letterSpacing: -0.3),
        headlineMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: base,
            letterSpacing: -0.3),
        titleLarge: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: base,
            letterSpacing: -0.2),
        titleMedium: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: base,
            letterSpacing: -0.1),
        bodyLarge: TextStyle(fontSize: 17, color: base, letterSpacing: -0.2),
        bodyMedium: TextStyle(fontSize: 15, color: base),
        bodySmall: TextStyle(fontSize: 13, color: base.withOpacity(0.6)),
        labelSmall: TextStyle(fontSize: 11, color: base.withOpacity(0.5)),
      );

  static InputDecorationTheme _inputDecoration(bool dark) =>
      InputDecorationTheme(
        filled: true,
        fillColor: dark ? BanjaColors.surfaceDark : BanjaColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      );
}

/// Custom theme extension for Banja-specific tokens
@immutable
class BanjaThemeExtension extends ThemeExtension<BanjaThemeExtension> {
  const BanjaThemeExtension({
    required this.sentBubble,
    required this.receivedBubble,
    required this.receivedBubbleText,
    required this.surface,
    required this.card,
    required this.textSecondary,
    required this.divider,
    required this.reactionBg,
  });

  const BanjaThemeExtension.light()
      : sentBubble = BanjaColors.sentBubble,
        receivedBubble = BanjaColors.receivedBubbleLight,
        receivedBubbleText = BanjaColors.receivedBubbleTextLight,
        surface = BanjaColors.surfaceLight,
        card = BanjaColors.cardLight,
        textSecondary = BanjaColors.textSecondaryLight,
        divider = BanjaColors.dividerLight,
        reactionBg = BanjaColors.reactionBgLight;

  const BanjaThemeExtension.dark()
      : sentBubble = BanjaColors.sentBubble,
        receivedBubble = BanjaColors.receivedBubbleDark,
        receivedBubbleText = BanjaColors.receivedBubbleTextDark,
        surface = BanjaColors.surfaceDark,
        card = BanjaColors.cardDark,
        textSecondary = BanjaColors.textSecondaryDark,
        divider = BanjaColors.dividerDark,
        reactionBg = BanjaColors.reactionBgDark;

  final Color sentBubble;
  final Color receivedBubble;
  final Color receivedBubbleText;
  final Color surface;
  final Color card;
  final Color textSecondary;
  final Color divider;
  final Color reactionBg;

  @override
  BanjaThemeExtension copyWith({
    Color? sentBubble,
    Color? receivedBubble,
    Color? receivedBubbleText,
    Color? surface,
    Color? card,
    Color? textSecondary,
    Color? divider,
    Color? reactionBg,
  }) =>
      BanjaThemeExtension(
        sentBubble: sentBubble ?? this.sentBubble,
        receivedBubble: receivedBubble ?? this.receivedBubble,
        receivedBubbleText: receivedBubbleText ?? this.receivedBubbleText,
        surface: surface ?? this.surface,
        card: card ?? this.card,
        textSecondary: textSecondary ?? this.textSecondary,
        divider: divider ?? this.divider,
        reactionBg: reactionBg ?? this.reactionBg,
      );

  @override
  BanjaThemeExtension lerp(BanjaThemeExtension? other, double t) {
    if (other == null) return this;
    return BanjaThemeExtension(
      sentBubble: Color.lerp(sentBubble, other.sentBubble, t)!,
      receivedBubble: Color.lerp(receivedBubble, other.receivedBubble, t)!,
      receivedBubbleText:
          Color.lerp(receivedBubbleText, other.receivedBubbleText, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      reactionBg: Color.lerp(reactionBg, other.reactionBg, t)!,
    );
  }
}