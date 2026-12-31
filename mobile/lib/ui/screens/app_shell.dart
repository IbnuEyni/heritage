import '../../core/utils/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import 'home/home_screen.dart';
import 'heritage/heritage_screen.dart';
import 'dictionary/dictionary_screen.dart';
import 'news/news_screen.dart';
import 'heroes/heroes_screen.dart';

class AppShell extends StatefulWidget {
  final int initialIndex;
  const AppShell({super.key, this.initialIndex = 0});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index;

  static const _screens = [
    HeritageScreen(),
    DictionaryScreen(),
    HomeScreen(),
    NewsScreen(),
    HeroesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex == 0 ? 2 : widget.initialIndex;
  }

  void _onTap(int i) {
    HapticFeedback.lightImpact();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: _FloatingNav(
        currentIndex: _index,
        onTap: _onTap,
        isDark: isDark,
      ),
    );
  }
}

// ── Floating nav ──────────────────────────────────────────────────────────────
class _FloatingNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _FloatingNav({
    required this.currentIndex,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final items = [
      _NavItem(Icons.account_balance_outlined, Icons.account_balance_rounded, l.navHeritage),
      _NavItem(Icons.menu_book_outlined,        Icons.menu_book_rounded,        l.navDictionary),
      _NavItem(Icons.home_rounded,              Icons.home_rounded,             l.navHome),
      _NavItem(Icons.newspaper_outlined,        Icons.newspaper_rounded,        l.navNews),
      _NavItem(Icons.shield_outlined,           Icons.shield_rounded,           l.navHeroes),
    ];

    final bg     = isDark ? AppColors.darkCard : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.10),
                blurRadius: 32,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.05),
                blurRadius: 20,
                spreadRadius: -4,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: items.asMap().entries.map((e) {
              final i   = e.key;
              final sel = currentIndex == i;
              return Expanded(
                child: _Tab(
                  item: e.value,
                  selected: sel,
                  isDark: isDark,
                  onTap: () => onTap(i),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ── Tab ───────────────────────────────────────────────────────────────────────
class _Tab extends StatefulWidget {
  final _NavItem item;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _Tab({
    required this.item,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.88,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _ctrl.reverse();
  void _onTapUp(_) { _ctrl.forward(); widget.onTap(); }
  void _onTapCancel() => _ctrl.forward();

  @override
  Widget build(BuildContext context) {
    final inactiveColor = widget.isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final sel = widget.selected;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _ctrl,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // amber gold active — matches bolt app
                color: sel ? AppColors.primary : Colors.transparent,
                boxShadow: sel
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 14,
                          spreadRadius: 0,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Icon(
                sel ? widget.item.activeIcon : widget.item.icon,
                // dark text on gold circle (like bolt app textOnAccent)
                color: sel ? AppColors.darkBg : inactiveColor,
                size: 21,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 10,
                fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                color: sel ? AppColors.primary : inactiveColor,
                letterSpacing: sel ? 0.2 : 0,
              ),
              child: Text(widget.item.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(this.icon, this.activeIcon, this.label);
}
