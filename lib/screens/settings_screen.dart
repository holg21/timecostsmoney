import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/notification_settings_provider.dart';
import '../providers/locale_provider.dart';

import '../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final themeConfig = ref.watch(themeProvider);
    final notificationSettings = ref.watch(notificationSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Profile Section
          if (user != null) ...[
            Text(
              AppLocalizations.of(context)!.profileTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _pickImage(context, ref),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: user.photoUrl != null
                        ? FileImage(File(user.photoUrl!))
                        : null,
                    child: user.photoUrl == null
                        ? const Icon(Icons.person, size: 40)
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName ?? 'User',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        user.email ?? '',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      _showEditNameDialog(context, ref, user.displayName),
                  icon: const Icon(Icons.edit),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _showChangePasswordDialog(context, ref),
                icon: const Icon(Icons.lock_reset),
                label: Text(AppLocalizations.of(context)!.changePassword),
              ),
            ),
            const Divider(height: 48),
          ],

          // Appearance Section
          Text(
            AppLocalizations.of(context)!.sectionAppearance,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ThemeModeCard(
                  icon: Icons.smartphone,
                  label: AppLocalizations.of(context)!.system,
                  isSelected: themeConfig.mode == ThemeMode.system,
                  onTap: () => ref
                      .read(themeProvider.notifier)
                      .setThemeMode(ThemeMode.system),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ThemeModeCard(
                  icon: Icons.light_mode,
                  label: AppLocalizations.of(context)!.light,
                  isSelected: themeConfig.mode == ThemeMode.light,
                  onTap: () => ref
                      .read(themeProvider.notifier)
                      .setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ThemeModeCard(
                  icon: Icons.dark_mode,
                  label: AppLocalizations.of(context)!.dark,
                  isSelected: themeConfig.mode == ThemeMode.dark,
                  onTap: () => ref
                      .read(themeProvider.notifier)
                      .setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),

          // Language Section
          Text(
            AppLocalizations.of(context)!.sectionLanguage,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          SegmentedButton<Locale>(
            segments: const [
              ButtonSegment<Locale>(
                value: Locale('en'),
                label: Text('English'),
                icon: Icon(Icons.language),
              ),
              ButtonSegment<Locale>(
                value: Locale('fr'),
                label: Text('Français'),
                icon: Icon(Icons.language),
              ),
            ],
            selected: {ref.watch(localeProvider)},
            onSelectionChanged: (Set<Locale> newSelection) {
              ref.read(localeProvider.notifier).setLocale(newSelection.first);
            },
          ),
          const SizedBox(height: 16),
          const Divider(),

          // Notifications
          ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(AppLocalizations.of(context)!.dailyReminder),
            subtitle: Text(notificationSettings.enabled
                ? AppLocalizations.of(context)!
                    .remindMeAt(notificationSettings.time.format(context))
                : AppLocalizations.of(context)!.remindersDisabled),
            trailing: Switch(
              value: notificationSettings.enabled,
              onChanged: (value) async {
                ref
                    .read(notificationSettingsProvider.notifier)
                    .setEnabled(value);
                if (value) {
                  await ref
                      .read(notificationServiceProvider)
                      .scheduleDailyNotification(notificationSettings.time);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Daily reminder scheduled')));
                  }
                } else {
                  await ref
                      .read(notificationServiceProvider)
                      .cancelNotifications();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reminders cancelled')));
                  }
                }
              },
            ),
            onTap: notificationSettings.enabled
                ? () async {
                    final TimeOfDay? picked = await showTimePicker(
                      context: context,
                      initialTime: notificationSettings.time,
                    );
                    if (picked != null && picked != notificationSettings.time) {
                      ref
                          .read(notificationSettingsProvider.notifier)
                          .setTime(picked);
                      // Reschedule with new time
                      await ref
                          .read(notificationServiceProvider)
                          .scheduleDailyNotification(picked);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(
                                'Reminder set for ${picked.format(context)}')));
                      }
                    }
                  }
                : null,
          ),
          const SizedBox(height: 8),
          const Divider(height: 48),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError),
              onPressed: () {
                ref.read(authServiceProvider).signOut();
              },
              icon: const Icon(Icons.logout),
              label: Text(AppLocalizations.of(context)!.logout),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      ref.read(authServiceProvider).updatePhotoUrl(pickedFile.path);
    }
  }

  void _showEditNameDialog(
      BuildContext context, WidgetRef ref, String? currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Display Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(authServiceProvider).updateDisplayName(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, WidgetRef ref) {
    final currentPassController = TextEditingController();
    final newPassController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPassController,
              decoration: const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPassController,
              decoration: const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await ref.read(authServiceProvider).changePassword(
                    currentPassController.text, newPassController.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Password changed successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeModeCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? colorScheme.primary : colorScheme.onSurface,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
