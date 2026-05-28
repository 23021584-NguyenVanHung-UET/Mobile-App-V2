import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/user_tier.dart';
import 'home_screen.dart';
import 'home_t1_screen.dart';

/// Tier-aware dashboard wrapper.
///
/// Reads the current [UserTier] from [tierProvider] and renders:
/// - **T1 (Viewer)**: [HomeT1Screen] — executive overview, color-coded.
/// - **T2 (Analyst)** / **T3 (Engineer)**: [HomeScreen] — full technical UI.
///
/// ### How to use
///
/// In [app_router.dart], replace the `HomeScreen` reference with
/// `DashboardScreen` to enable tier-based switching:
///
/// ```dart
/// GoRoute(
///   path: RoutePaths.home,
///   builder: (context, state) => const DashboardScreen(),
/// ),
/// ```
///
/// To test different tiers during development, change the provider
/// value anywhere:
///
/// ```dart
/// ref.read(tierProvider.notifier).state = UserTier.t1;
/// ```
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = ref.watch(tierProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: tier.isTechnical
          ? const HomeScreen(key: ValueKey('home_t2t3'))
          : const HomeT1Screen(key: ValueKey('home_t1')),
    );
  }
}
