import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

import '../../../core/app/app_router.dart';
import '../../shadow_mvp/design/shadow_design_tokens.dart';

@RoutePage()
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<_NavigationItem> _navigationItems = [
    _NavigationItem(
      label: 'Trang chủ',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavigationItem(
      label: 'Thư viện',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    _NavigationItem(
      label: 'Luyện tập',
      icon: Icons.headphones_outlined,
      activeIcon: Icons.headphones_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AutoTabsScaffold(
      routes: const [HomeRoute(), LibraryRoute(), PracticeRoute()],
      bottomNavigationBuilder: _buildBottomNavigationBar,
    );
  }

  Widget _buildBottomNavigationBar(
    BuildContext context,
    TabsRouter tabsRouter,
  ) {
    return KeyboardVisibilityBuilder(
      builder: (context, isKeyboardVisible) {
        if (isKeyboardVisible) return const SizedBox.shrink();
        return _buildEditorialBottomBar(tabsRouter);
      },
    );
  }

  Widget _buildEditorialBottomBar(TabsRouter tabsRouter) {
    return Container(
      decoration: const BoxDecoration(
        color: ShadowColors.paper,
        border: Border(top: BorderSide(color: ShadowColors.divider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Theme(
          data: Theme.of(context).copyWith(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: tabsRouter.activeIndex,
            onTap: tabsRouter.setActiveIndex,
            backgroundColor: ShadowColors.paper,
            elevation: 0,
            selectedItemColor: ShadowColors.ink,
            unselectedItemColor: ShadowColors.muted,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            selectedLabelStyle: ShadowType.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ShadowColors.ink,
            ),
            unselectedLabelStyle: ShadowType.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ShadowColors.muted,
            ),
            items: [
              for (final item in _navigationItems)
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Icon(item.icon, size: 23),
                  ),
                  activeIcon: Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Icon(item.activeIcon, size: 23),
                  ),
                  label: item.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
