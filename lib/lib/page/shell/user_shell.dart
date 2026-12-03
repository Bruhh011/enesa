import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/wishlist/wishlist_bloc.dart';
import '../../bloc/wishlist/wishlist_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/common/app_dialog.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const _items = <_NavItem>[
  _NavItem('Beranda', Icons.home_outlined, Icons.home_rounded),
  _NavItem('Jelajahi', Icons.explore_outlined, Icons.explore),
  _NavItem('Penyelenggara', Icons.groups_outlined, Icons.groups_rounded),
  _NavItem('Wishlist', Icons.favorite_border_rounded, Icons.favorite_rounded),
  _NavItem('Profil', Icons.person_outline_rounded, Icons.person_rounded),
];

/// Kerangka navigasi mahasiswa. Layar sempit: bottom navigation.
/// Layar lebar / landscape: NavigationRail di kiri + konten dibatasi lebarnya.
class UserShell extends StatelessWidget {
  const UserShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _select(int i) => navigationShell.goBranch(
        i,
        initialLocation: i == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    final useRail = context.useRail;
    final expanded = context.isExpanded;

    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.contentMax),
        child: navigationShell,
      ),
    );

    return BlocListener<WishlistBloc, WishlistState>(
      listener: (context, state) {
        if (state is WishlistError) {
          showErrorDialog(context,
              title: 'Wishlist Gagal Diperbarui', message: state.message);
        }
      },
      child: Scaffold(
        body: useRail
            ? Row(
                children: [
                  SafeArea(
                    right: false,
                    child: NavigationRail(
                      backgroundColor: Colors.white,
                      selectedIndex: navigationShell.currentIndex,
                      onDestinationSelected: _select,
                      extended: expanded,
                      labelType: expanded
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Icon(Icons.event_available_rounded,
                            color: AppColors.primary),
                      ),
                      destinations: [
                        for (final it in _items)
                          NavigationRailDestination(
                            icon: Icon(it.icon),
                            selectedIcon: Icon(it.selectedIcon),
                            label: Text(it.label),
                          ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: content),
                ],
              )
            : content,
        bottomNavigationBar: useRail
            ? null
            : NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _select,
                destinations: [
                  for (final it in _items)
                    NavigationDestination(
                      icon: Icon(it.icon),
                      selectedIcon: Icon(it.selectedIcon),
                      label: it.label,
                    ),
                ],
              ),
      ),
    );
  }
}
