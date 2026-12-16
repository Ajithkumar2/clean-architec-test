import 'package:auto_route/auto_route.dart';
import 'package:cchelper/features/auth/domain/entities/app_user.dart';
import 'package:cchelper/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cchelper/features/auth/presentation/bloc/auth_event.dart';
import 'package:cchelper/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  bool _notificationsEnabled = true;
  bool _compactView = false;
  String _selectedDiet = 'None';

  final List<String> _dietaryOptions = [
    'None',
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Keto',
    'High-Protein',
  ];

  Future<void> _confirmSignOut(BuildContext context) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const SignOutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Settings'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Profile Card
          BlocSelector<AuthBloc, AuthState, AppUser?>(
            selector: (state) => state is Authenticated ? state.user : null,
            builder: (context, user) {
              final photoUrl = user?.photoUrl;
              final displayName = (user?.displayName?.trim().isNotEmpty ?? false)
                  ? user!.displayName!
                  : 'CcHelper User';
              final email = user?.email ?? '';

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                            ? NetworkImage(photoUrl)
                            : null,
                        child: (photoUrl == null || photoUrl.isEmpty)
                            ? Icon(
                                Icons.person_rounded,
                                size: 34,
                                color: theme.colorScheme.onPrimaryContainer,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Meal Planner Preferences
          Text(
            'Meal Planner Preferences',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restaurant_rounded),
                  title: const Text('Dietary Preference'),
                  subtitle: Text(_selectedDiet),
                  trailing: DropdownButton<String>(
                    value: _selectedDiet,
                    underline: const SizedBox(),
                    items: _dietaryOptions.map((diet) {
                      return DropdownMenuItem<String>(
                        value: diet,
                        child: Text(diet),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedDiet = val);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Meal Reminders'),
                  subtitle: const Text('Receive notifications for meal times'),
                  value: _notificationsEnabled,
                  onChanged: (val) => setState(() => _notificationsEnabled = val),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.view_compact_outlined),
                  title: const Text('Compact View'),
                  subtitle: const Text('Display smaller meal cards'),
                  value: _compactView,
                  onChanged: (val) => setState(() => _compactView = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // App Details
          Text(
            'App Information',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(Icons.apps_rounded),
                  title: Text('Application Name'),
                  trailing: Text(
                    'CcHelper',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(Icons.tag_rounded),
                  title: Text('Application ID'),
                  trailing: Text(
                    'com.mealplanner.cchelper',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('Version'),
                  trailing: Text(
                    '1.0.0+2',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sign out
          Center(
            child: TextButton.icon(
              icon: Icon(Icons.logout_rounded, color: theme.colorScheme.error),
              label: Text(
                'Sign Out',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onPressed: () => _confirmSignOut(context),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
