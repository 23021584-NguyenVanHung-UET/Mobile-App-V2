import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/mfa_screen.dart';
import '../../features/auth/presentation/screens/biometric_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/monitor/presentation/screens/topology_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.mfa,
        builder: (context, state) => const MfaScreen(),
      ),
      GoRoute(
        path: RoutePaths.biometric,
        builder: (context, state) => const BiometricScreen(),
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.topology,
        builder: (context, state) => const TopologyScreen(),
      ),
      GoRoute(
        path: RoutePaths.tasks,
        builder: (context, state) => const TasksScreen(),
      ),
    ],
  );
});
