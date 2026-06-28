import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/services/football_api_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SettingsHeader(),
              SizedBox(height: 24),
              _SettingsSectionTitle(title: 'Display'),
              SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.dark_mode_rounded,
                title: 'Theme Mode',
                subtitle: 'Currently Dark',
              ),
              SizedBox(height: 22),
              _SettingsSectionTitle(title: 'Data'),
              SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.cached_rounded,
                title: 'Clear Cache',
                subtitle: 'Remove locally stored API data',
                onTap: () async {
                  await FootballApiService.clearCache();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cache cleared successfully.'),
                    ),
                  );
                },
              ),
              SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.update_rounded,
                title: 'Update Frequency',
                subtitle: 'Refresh manually or when opening app',
              ),
              SizedBox(height: 22),
              _SettingsSectionTitle(title: 'Notifications'),
              SizedBox(height: 10),
              _SwitchTile(
                icon: Icons.notifications_active_rounded,
                title: 'Match Reminders',
                subtitle: 'For favorite team matches',
                value: true,
              ),
              SizedBox(height: 10),
              _SwitchTile(
                icon: Icons.sports_soccer_rounded,
                title: 'Favorite Team Alerts',
                subtitle: 'Useful updates only',
                value: false,
              ),
              SizedBox(height: 22),
              _SettingsSectionTitle(title: 'API Info'),
              SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.storage_rounded,
                title: 'football-data.org',
                subtitle: 'Powered by Football Data API',
              ),
              SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'About GoalLine',
                subtitle: 'Version 1.0.0',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: TextStyle(
            color: AppColors.primaryGreen,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Manage app preferences and local data.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.primaryGreen,
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return _TileContainer(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen),
          const SizedBox(width: 14),
          Expanded(
            child: _TileText(title: title, subtitle: subtitle),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;

  @override
  Widget build(BuildContext context) {
    return _TileContainer(
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen),
          const SizedBox(width: 14),
          Expanded(
            child: _TileText(title: title, subtitle: subtitle),
          ),
          Switch(value: value, onChanged: (_) {}),
        ],
      ),
    );
  }
}

class _TileContainer extends StatelessWidget {
  const _TileContainer({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
Widget build(BuildContext context) {
  return Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    ),
  );
}
}

class _TileText extends StatelessWidget {
  const _TileText({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}
