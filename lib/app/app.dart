import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'theme.dart';
import 'widgets/app_drawer.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/budgets/budgets_screen.dart';
import '../features/coalitions/coalitions_screen.dart';
import '../features/coalitions/create_coalition_screen.dart';
import '../features/coalitions/coalition_detail_screen.dart';
import '../features/goals/goals_screen.dart';
import '../features/savings_growth/savings_growth_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/education/education_screen.dart';
import '../features/education/course_detail_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/quick_add/quick_add_screen.dart';
import '../features/ai/assistant_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/otp_request_screen.dart';
import '../features/auth/otp_verify_screen.dart';
import '../features/auth/pin_setup_screen.dart';
import '../features/auth/pin_unlock_screen.dart';
import '../features/debts/debts_screen.dart';
import '../features/projects/projects_screen.dart';
import '../features/assets/assets_screen.dart';
import '../features/imports_exports/imports_exports_screen.dart';
import '../features/profile/profile_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/dashboard',
      routes: [
        GoRoute(path: '/dashboard', builder: (c, s) => const DashboardScreen()),
        GoRoute(path: '/transactions', builder: (c, s) => const TransactionsScreen()),
        GoRoute(path: '/budgets', builder: (c, s) => const BudgetsScreen()),
        GoRoute(path: '/coalitions', builder: (c, s) => const CoalitionsScreen()),
        GoRoute(path: '/coalitions/create', builder: (c, s) => const CreateCoalitionScreen()),
        GoRoute(path: '/coalitions/detail', builder: (c, s) => const CoalitionDetailScreen()),
        GoRoute(path: '/goals', builder: (c, s) => const GoalsScreen()),
        GoRoute(path: '/savings', builder: (c, s) => const SavingsGrowthScreen()),
        GoRoute(path: '/reports', builder: (c, s) => const ReportsScreen()),
        GoRoute(path: '/education', builder: (c, s) => const EducationScreen()),
        GoRoute(path: '/education/course', builder: (c, s) => const CourseDetailScreen()),
        GoRoute(path: '/notifications', builder: (c, s) => const NotificationsScreen()),
        GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
        GoRoute(path: '/add', builder: (c, s) => const QuickAddScreen()),
        GoRoute(path: '/assistant', builder: (c, s) => const AssistantScreen()),
        // Auth & onboarding
        GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
        GoRoute(path: '/auth/otp/request', builder: (c, s) => const OtpRequestScreen()),
        GoRoute(path: '/auth/otp/verify', builder: (c, s) => const OtpVerifyScreen()),
        GoRoute(path: '/auth/pin/setup', builder: (c, s) => const PinSetupScreen()),
        GoRoute(path: '/auth/pin/unlock', builder: (c, s) => const PinUnlockScreen()),
        // Additional modules
        GoRoute(path: '/debts', builder: (c, s) => const DebtsScreen()),
        GoRoute(path: '/projects', builder: (c, s) => const ProjectsScreen()),
        GoRoute(path: '/assets', builder: (c, s) => const AssetsScreen()),
        GoRoute(path: '/imports', builder: (c, s) => const ImportsExportsScreen()),
        GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
      ],
    );

    return MaterialApp.router(
      title: 'MyFinancer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}

/// Base scaffold used by most feature screens to keep Drawer consistent.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.title, required this.body, this.fab});

  final String title;
  final Widget body;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: const AppDrawer(),
      body: body,
      floatingActionButton: fab,
    );
  }
}
