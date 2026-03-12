import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mind_ease_ui/profile/profile_screen.dart';
import 'package:mind_ease_ui/screens/MusicScreen.dart';
import 'package:mind_ease_ui/screens/chat_screen.dart';
import 'package:mind_ease_ui/screens/home_screen.dart';
import 'package:mind_ease_ui/theme/me_theme.dart';
import 'package:mind_ease_ui/widgets/glass.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  static final ValueNotifier<int> currentIndex = ValueNotifier<int>(0);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final List<Widget> _screens = const [
    HomeScreen(),
    ChatScreen(),
    MusicScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MainNavigation.currentIndex,
      builder: (context, index, _) {
        return Scaffold(
          extendBody: true,
          body: IndexedStack(index: index, children: _screens),
          bottomNavigationBar: _NeonGlassNavBar(
            currentIndex: index,
            onTap: (i) => MainNavigation.currentIndex.value = i,
          ),
        );
      },
    );
  }
}

class _NeonGlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NeonGlassNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = const <_NavItem>[
      _NavItem(icon: Icons.home_rounded, label: 'Home'),
      _NavItem(icon: Icons.chat_bubble_rounded, label: 'Chat'),
      _NavItem(icon: Icons.music_note_rounded, label: 'Music'),
      _NavItem(icon: Icons.person_rounded, label: 'Profile'),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: Glass(
          radius: 22,
          child: SizedBox(
            height: 70,
            child: Row(
              children: List.generate(items.length, (i) {
                final selected = i == currentIndex;
                final grad = i.isEven ? MeTheme.gradPrimary : MeTheme.gradSecondary;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.all(10),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: selected ? grad : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 22,
                            color: selected
                                ? Colors.white
                                : Colors.white.withOpacity(0.75),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            child: selected
                                ? Row(
                                    children: [
                                      const SizedBox(width: 8),
                                      Text(
                                        items[i].label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}