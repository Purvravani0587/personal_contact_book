import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/contact_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final contactProvider = context.watch<ContactProvider>();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Text(
                'Settings',
                style: Theme.of(context)
                    .textTheme
                    .headlineLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),

          // Profile summary
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ProfileCard(
                totalContacts: contactProvider.totalContacts,
                totalFavorites: contactProvider.totalFavorites,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Appearance
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'Appearance',
              children: [
                _SettingsTile(
                  icon: isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  iconColor: isDark ? Colors.amber : AppTheme.primaryColor,
                  title: 'Dark Mode',
                  subtitle: isDark ? 'Currently dark' : 'Currently light',
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    activeThumbColor: AppTheme.primaryColor,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Data management
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'Data Management',
              children: [
                _SettingsTile(
                  icon: Icons.upload_rounded,
                  iconColor: const Color(0xFF10B981),
                  title: 'Export Contacts',
                  subtitle: 'Save contacts as JSON file',
                  onTap: () => _exportContacts(context, contactProvider),
                ),
                const Divider(height: 1, indent: 60),
                _SettingsTile(
                  icon: Icons.download_rounded,
                  iconColor: AppTheme.primaryColor,
                  title: 'Import Contacts',
                  subtitle: 'Load contacts from JSON file',
                  onTap: () => _showImportDialog(context, contactProvider),
                ),
                const Divider(height: 1, indent: 60),
                _SettingsTile(
                  icon: Icons.delete_sweep_rounded,
                  iconColor: Colors.red.shade500,
                  title: 'Clear All Contacts',
                  subtitle: 'Permanently delete all contacts',
                  onTap: () => _confirmClearAll(context, contactProvider),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // About
          SliverToBoxAdapter(
            child: _SettingsSection(
              title: 'About',
              children: [
                _SettingsTile(
                  icon: Icons.info_rounded,
                  iconColor: AppTheme.primaryColor,
                  title: 'App Version',
                  subtitle: AppConstants.appVersion,
                ),
                const Divider(height: 1, indent: 60),
                _SettingsTile(
                  icon: Icons.contacts_rounded,
                  iconColor: AppTheme.secondaryColor,
                  title: 'ContactBook',
                  subtitle: 'Your contacts, beautifully organized',
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Future<void> _exportContacts(
      BuildContext context, ContactProvider provider) async {
    try {
      final path = await provider.exportContacts();
      if (context.mounted) {
        AppHelpers.showSnackBar(context, 'Exported to: $path');
      }
    } catch (e) {
      if (context.mounted) {
        AppHelpers.showSnackBar(context, 'Export failed: $e', isError: true);
      }
    }
  }

  void _showImportDialog(
      BuildContext context, ContactProvider provider) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Import Contacts'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Enter the full path to your contacts JSON file:'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                hintText: '/path/to/contacts.json',
                labelText: 'File Path',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              if (ctrl.text.trim().isEmpty) return;
              try {
                final count =
                    await provider.importContacts(ctrl.text.trim());
                if (context.mounted) {
                  AppHelpers.showSnackBar(
                      context, 'Imported $count contacts');
                }
              } catch (e) {
                if (context.mounted) {
                  AppHelpers.showSnackBar(context, 'Import failed: $e',
                      isError: true);
                }
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(
      BuildContext context, ContactProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear All Contacts'),
        content: const Text(
            'This will permanently delete ALL contacts. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final contacts = List.from(provider.contacts);
              for (final c in contacts) {
                await provider.deleteContact(c.id);
              }
              if (context.mounted) {
                AppHelpers.showSnackBar(context, 'All contacts deleted');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final int totalContacts;
  final int totalFavorites;

  const _ProfileCard({
    required this.totalContacts,
    required this.totalFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF8B7FFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.contacts_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ContactBook',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalContacts contacts · $totalFavorites favorites',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: trailing ??
          (onTap != null
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.darkSubText
                      : AppTheme.lightSubText,
                )
              : null),
    );
  }
}
