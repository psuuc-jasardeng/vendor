import 'package:flutter/material.dart';
import 'package:vendor/screens/maps/map_screen.dart';
import 'package:vendor/screens/orders/orders_screen.dart';
import 'package:vendor/screens/profile/profile_screen.dart';
import 'package:vendor/screens/vendor_home_screen.dart';
import '../theme/app_theme.dart';

/// Bottom navigation bar for the vendor app.
///
/// [currentIndex] tells the bar which tab is active (0 = Home, 1 = Map,
/// 2 = Orders, 3 = Profile) so the highlight reflects the screen you're
/// actually on, instead of always showing "Home" as selected.
///
/// Tapping a tab uses a fast fade transition (instead of the default
/// slide) so switching tabs feels lighter, and `pushReplacement` so tabs
/// swap in place rather than stacking endlessly on top of each other.
/// If this bar lives inside an `IndexedStack`-based shell instead, pass
/// [onTap] and it will be used instead of the default navigation.
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  static const List<_NavDestination> _destinations = [
    _NavDestination(icon: Icons.home_rounded, label: 'Home'),
    _NavDestination(icon: Icons.map_outlined, label: 'Map'),
    _NavDestination(icon: Icons.receipt_long_outlined, label: 'Orders'),
    _NavDestination(icon: Icons.person_outline_rounded, label: 'Profile'),
  ];

  void _handleTap(BuildContext context, int index) {
    if (index == currentIndex) return; // already on this tab

    if (onTap != null) {
      onTap!(index);
      return;
    }

    final Widget screen = switch (index) {
      0 => const VendorHomeScreen(),
      1 => const MapScreen(),
      2 => const OrdersScreen(),
      3 => const ProfileScreen(),
      _ => const VendorHomeScreen(),
    };

    Navigator.of(context).pushReplacement(_fadeRoute(screen));
  }

  /// A quick, subtle cross-fade — much lighter than the default
  /// slide-in-from-the-right page transition, and reads as an
  /// instant "swap" appropriate for a bottom tab bar.
  static PageRouteBuilder _fadeRoute(Widget screen) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_destinations.length, (index) {
              final destination = _destinations[index];
              return BottomNavItem(
                icon: destination.icon,
                label: destination.label,
                isSelected: currentIndex == index,
                onTap: () => _handleTap(context, index),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  final IconData icon;
  final String label;
  const _NavDestination({required this.icon, required this.label});
}

class BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const BottomNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // AnimatedContainer smooths the pill highlight sliding in/out
          // and the icon color change when you switch tabs.
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: 52,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                icon,
                key: ValueKey(isSelected),
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(label),
          ),
        ],
      ),
    );
  }
}