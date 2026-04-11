// lib/screens/home/home_screen.dart
// Main home screen with three tabs: Chats, Calls, People.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';
import 'chats_tab.dart';
import 'calls_tab.dart';
import 'people_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (_tabController.index != _currentIndex) {
          setState(() => _currentIndex = _tabController.index);
        }
      });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = context.watch<ChatProvider>();

    return Scaffold(
      appBar: _buildAppBar(context, isDark, provider),
      body: TabBarView(
        controller: _tabController,
        children: const [
          ChatsTab(),
          CallsTab(),
          PeopleTab(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    bool isDark,
    ChatProvider provider,
  ) {
    return AppBar(
      // Left: Edit button
      leading: TextButton(
        onPressed: () {},
        child: const Text(
          'Edit',
          style: TextStyle(
            color: BanjaColors.sentBubble,
            fontSize: 16,
          ),
        ),
      ),
      leadingWidth: 60,

      // Centre: App name
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [BanjaColors.accent, Color(0xFF007AFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.chat_bubble_rounded,
                color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          const Text(
            'Banja',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),

      // Right: Dark mode + compose
      actions: [
        IconButton(
          icon: Icon(
            isDark ? CupertinoIcons.sun_max_fill : CupertinoIcons.moon_fill,
            color: BanjaColors.sentBubble,
          ),
          onPressed: () => context.read<ChatProvider>().toggleDarkMode(),
        ),
        IconButton(
          icon: const Icon(CupertinoIcons.square_pencil,
              color: BanjaColors.sentBubble),
          onPressed: () {
            // TODO: new chat
          },
        ),
      ],

      // Tabs
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(44),
        child: TabBar(
          controller: _tabController,
          tabs: [
            _Tab(
              label: 'Chats',
              badgeCount: provider.totalUnread,
              index: 0,
              current: _currentIndex,
            ),
            _Tab(label: 'Calls', index: 1, current: _currentIndex),
            _Tab(label: 'People', index: 2, current: _currentIndex),
          ],
          indicatorWeight: 2,
          indicatorPadding:
              const EdgeInsets.symmetric(horizontal: 20),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.index,
    required this.current,
    this.badgeCount = 0,
  });

  final String label;
  final int index;
  final int current;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final isSelected = index == current;
    return Tab(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -14,
              top: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: BanjaColors.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}