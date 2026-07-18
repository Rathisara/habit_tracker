import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_router.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final user = authProvider.currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(Icons.person_rounded, color: colorScheme.primary, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Habit Tracker User',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(user?.email ?? 'No email available'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile.adaptive(
                value: themeProvider.isDarkMode,
                onChanged: (_) => context.read<ThemeProvider>().toggleTheme(),
                title: const Text('Dark Mode'),
                subtitle: const Text('Switch between light and dark themes'),
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Logout',
              isLoading: authProvider.isLoading,
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (context.mounted) {
                  context.goNamed(AppRoutes.loginName);
                }
              },
            ),
            if (authProvider.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(authProvider.errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}