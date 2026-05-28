import 'dart:ui';
import 'package:flutter/material.dart';

class V2BottomNavbar extends StatefulWidget {
  final int initialIcon;
  final ValueChanged<int>? onIconChanged;
  final EdgeInsetsGeometry? margin;

  const V2BottomNavbar({
    super.key,
    this.initialIcon = 0,
    this.onIconChanged,
    this.margin,
  });

  @override
  State<V2BottomNavbar> createState() => _V2BottomNavbarState();
}

class _V2BottomNavbarState extends State<V2BottomNavbar> {
  late int _selectedIcon;

  @override
  void initState() {
    super.initState();
    _selectedIcon = widget.initialIcon;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ??
          const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0F0B1E).withValues(alpha: 0.80),
                  const Color(0xFF0F0B1E).withValues(alpha: 0.55),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.40),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: _buildIconRow(),
          ),
        ),
      ),
    );
  }

  Widget _buildIconRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildNavItem(
          index: 0,
          icon: Icons.home_outlined,
          label: 'Home',
        ),
        _buildNavItem(
          index: 1,
          icon: Icons.notifications_none_rounded,
          label: 'Alerts',
          badgeCount: 12,
        ),
        _buildNavItem(
          index: 2,
          icon: Icons.folder_outlined,
          label: 'Cases',
          badgeCount: 5,
        ),
        _buildNavItem(
          index: 3,
          icon: Icons.auto_awesome_rounded,
          label: 'AI',
        ),
        _buildNavItem(
          index: 4,
          icon: Icons.settings_outlined,
          label: 'Settings',
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
  }) {
    final selected = _selectedIcon == index;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedIcon = index);
        widget.onIconChanged?.call(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? const Color(0xFF1E1735).withValues(alpha: 0.7)
              : Colors.transparent,
          border: Border.all(
            color: selected
                ? const Color(0xFF1E5EFF).withValues(alpha: 0.25)
                : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? const Color(0xFF00D4FF)
                      : Colors.white.withValues(alpha: 0.45),
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -10,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF334B),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF334B)
                                .withValues(alpha: 0.4),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Center(
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
