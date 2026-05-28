import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/mfa_screen.dart';
import '../../features/auth/presentation/screens/biometric_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/monitor/presentation/screens/topology_screen.dart';
import '../../features/alerts/presentation/screens/alert_detail_screen.dart';
import '../../features/alerts/presentation/screens/alerts_screen.dart';
import '../../features/siem/presentation/screens/siem_dashboard_screen.dart';
import '../../features/tasks/presentation/screens/task_detail_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/ai_chat/presentation/screens/chat_sessions_screen.dart';
import '../../features/ai_chat/presentation/screens/chat_screen.dart';
import '../../features/soar/presentation/screens/soar_dashboard_screen.dart';
import '../../features/soar/presentation/screens/soar_engine_screen.dart';
import '../../features/soar/presentation/screens/soar_tickets_screen.dart';
import '../../features/soar/presentation/screens/soar_analytics_screen.dart';
import '../../features/waf/presentation/screens/waf_dashboard_screen.dart';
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
      GoRoute(
        path: RoutePaths.siemDashboard,
        builder: (context, state) => const SiemDashboardScreen(),
      ),
      GoRoute(
        path: RoutePaths.alerts,
        builder: (context, state) => const AlertsScreen(),
      ),
      GoRoute(
        path: RoutePaths.alertDetail,
        builder: (context, state) =>
            AlertDetailScreen(alert: state.extra! as AlertItem),
      ),
      GoRoute(
        path: RoutePaths.taskDetail,
        builder: (context, state) =>
            TaskDetailScreen(task: state.extra! as TaskItem),
      ),
      GoRoute(
        path: RoutePaths.aiSessions,
        builder: (context, state) => const ChatSessionsScreen(),
      ),
      GoRoute(
        path: RoutePaths.aiChat,
        builder: (context, state) =>
            ChatScreen(chatContext: state.extra as ChatContext?),
      ),
      GoRoute(
        path: RoutePaths.soarHome,
        builder: (context, state) => const SoarDashboardScreen(),
      ),
      GoRoute(
        path: RoutePaths.soarEngine,
        builder: (context, state) => const SoarEngineScreen(),
      ),
      GoRoute(
        path: RoutePaths.soarTickets,
        builder: (context, state) => const SoarTicketsScreen(),
      ),
      GoRoute(
        path: RoutePaths.soarAnalytics,
        builder: (context, state) => const SoarAnalyticsScreen(),
      ),
      GoRoute(
        path: RoutePaths.wafDashboard,
        builder: (context, state) => const WafDashboardScreen(),
      ),
    ],
  );
});
