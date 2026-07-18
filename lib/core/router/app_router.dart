import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/habits/models/habit_model.dart';
import '../../features/habits/screens/add_habit_screen.dart';
import '../../shared/widgets/bottom_nav_shell.dart';

class AppRoutes {
  AppRoutes._();

  static const splashPath = '/';
  static const loginPath = '/login';
  static const registerPath = '/register';
  static const homePath = '/home';
  static const addHabitPath = '/add-habit';
  static const statisticsPath = '/statistics';
  static const profilePath = '/profile';

  static const splashName = 'splash';
  static const loginName = 'login';
  static const registerName = 'register';
  static const homeName = 'home';
  static const addHabitName = 'addHabit';
  static const statisticsName = 'statistics';
  static const profileName = 'profile';
}

class AppRouter {
  AppRouter._();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: AppRoutes.splashPath,
      refreshListenable: authProvider,
      redirect: (BuildContext context, GoRouterState state) {
        final isInitializing = authProvider.isInitializing;
        final isAuthenticated = authProvider.isAuthenticated;
        final location = state.matchedLocation;
        final onAuthPage = location == AppRoutes.loginPath || location == AppRoutes.registerPath;
        final onSplashPage = location == AppRoutes.splashPath;

        if (isInitializing) {
          return onSplashPage ? null : AppRoutes.splashPath;
        }

        if (!isAuthenticated) {
          return onAuthPage ? null : AppRoutes.loginPath;
        }

        if (onSplashPage || onAuthPage) {
          return AppRoutes.homePath;
        }

        return null;
      },
      routes: [
        GoRoute(name: AppRoutes.splashName, path: AppRoutes.splashPath, builder: (context, state) => const SplashScreen()),
        GoRoute(name: AppRoutes.loginName, path: AppRoutes.loginPath, builder: (context, state) => const LoginScreen()),
        GoRoute(name: AppRoutes.registerName, path: AppRoutes.registerPath, builder: (context, state) => const RegisterScreen()),
        GoRoute(name: AppRoutes.homeName, path: AppRoutes.homePath, builder: (context, state) => const BottomNavShell(initialIndex: 0)),
        GoRoute(
          name: AppRoutes.addHabitName,
          path: AppRoutes.addHabitPath,
          builder: (context, state) {
            final habit = state.extra;
            return AddHabitScreen(habit: habit is HabitModel ? habit : null);
          },
        ),
        GoRoute(name: AppRoutes.statisticsName, path: AppRoutes.statisticsPath, builder: (context, state) => const BottomNavShell(initialIndex: 1)),
        GoRoute(name: AppRoutes.profileName, path: AppRoutes.profilePath, builder: (context, state) => const BottomNavShell(initialIndex: 2)),
      ],
    );
  }
}