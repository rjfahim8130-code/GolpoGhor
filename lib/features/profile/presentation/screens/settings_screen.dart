// File: lib/features/profile/presentation/screens/settings_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../routing/route_names.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const Color _bgLight = Color(0xFFFFFFFF);
  static const Color _bgDark = Color(0xFF18191A);
  static const Color _brandGreen = Color(0xFF159447);

  bool _pushEnabled = true;
  bool _likesEnabled = true;
  bool _commentsEnabled = true;
  bool _mentionsEnabled = true;
  bool _followersEnabled = true;
  bool _authorUpdatesEnabled = true;
  bool _savedContentUpdatesEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _pushEnabled = prefs.getBool('notif_push') ?? true;
      _likesEnabled = prefs.getBool('notif_likes') ?? true;
      _commentsEnabled = prefs.getBool('notif_comments') ?? true;
      _mentionsEnabled = prefs.getBool('notif_mentions') ?? true;
      _followersEnabled = prefs.getBool('notif_followers') ?? true;
      _authorUpdatesEnabled =
          prefs.getBool('notif_author_updates') ?? true;
      _savedContentUpdatesEnabled =
          prefs.getBool('notif_saved_updates') ?? true;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);

    if (value && key == 'notif_push') {
      PushNotificationService.instance.showNotification(
        id: 1,
        title: 'GolpoGhor',
        body: 'Notifications turned on!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentMode = ref.watch(themeModeProvider);
    final localeCode = ref.read(localeProvider.notifier).currentCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? _bgDark : _bgLight;
    final primaryText =
        isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final dividerColor =
        isDark ? const Color(0xFF3E4042) : const Color(0xFFE4E6EB);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(l10n.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          _sectionTitle(context, l10n.theme),
          RadioListTile<ThemeMode>(
            title: Text(l10n.system),
            value: ThemeMode.system,
            groupValue: currentMode,
            activeColor: _brandGreen,
            onChanged: (v) {
              if (v != null) ref.read(themeModeProvider.notifier).setMode(v);
            },
          ),
          RadioListTile<ThemeMode>(
            title: Text(l10n.light),
            value: ThemeMode.light,
            groupValue: currentMode,
            activeColor: _brandGreen,
            onChanged: (v) {
              if (v != null) ref.read(themeModeProvider.notifier).setMode(v);
            },
          ),
          RadioListTile<ThemeMode>(
            title: Text(l10n.dark),
            value: ThemeMode.dark,
            groupValue: currentMode,
            activeColor: _brandGreen,
            onChanged: (v) {
              if (v != null) ref.read(themeModeProvider.notifier).setMode(v);
            },
          ),
          Divider(color: dividerColor),
          _sectionTitle(context, l10n.language),
          RadioListTile<String>(
            title: Text(l10n.system),
            subtitle: Text(
              l10n.systemLanguageHint,
              style: const TextStyle(fontSize: 12),
            ),
            value: 'system',
            groupValue: localeCode,
            activeColor: _brandGreen,
            onChanged: (v) {
              if (v != null) ref.read(localeProvider.notifier).setLocale(v);
            },
          ),
          RadioListTile<String>(
            title: Text(l10n.bangla),
            value: 'bn',
            groupValue: localeCode,
            activeColor: _brandGreen,
            onChanged: (v) {
              if (v != null) ref.read(localeProvider.notifier).setLocale(v);
            },
          ),
          RadioListTile<String>(
            title: Text(l10n.english),
            value: 'en',
            groupValue: localeCode,
            activeColor: _brandGreen,
            onChanged: (v) {
              if (v != null) ref.read(localeProvider.notifier).setLocale(v);
            },
          ),
          Divider(color: dividerColor),
          _sectionTitle(context, l10n.notificationControls),
          SwitchListTile(
            title: Text(
              l10n.pushNotifications,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(l10n.pushNotificationsDesc),
            value: _pushEnabled,
            activeColor: _brandGreen,
            onChanged: (v) {
              setState(() => _pushEnabled = v);
              _saveSetting('notif_push', v);
            },
          ),
          if (_pushEnabled) ...[
            SwitchListTile(
              title: Text(l10n.like),
              value: _likesEnabled,
              activeColor: _brandGreen,
              onChanged: (v) {
                setState(() => _likesEnabled = v);
                _saveSetting('notif_likes', v);
              },
            ),
            SwitchListTile(
              title: Text(l10n.comment),
              value: _commentsEnabled,
              activeColor: _brandGreen,
              onChanged: (v) {
                setState(() => _commentsEnabled = v);
                _saveSetting('notif_comments', v);
              },
            ),
            SwitchListTile(
              title: Text(l10n.notifMentioned),
              value: _mentionsEnabled,
              activeColor: _brandGreen,
              onChanged: (v) {
                setState(() => _mentionsEnabled = v);
                _saveSetting('notif_mentions', v);
              },
            ),
            SwitchListTile(
              title: Text(l10n.follow),
              value: _followersEnabled,
              activeColor: _brandGreen,
              onChanged: (v) {
                setState(() => _followersEnabled = v);
                _saveSetting('notif_followers', v);
              },
            ),
            SwitchListTile(
              title: Text(l10n.authorUpdates),
              subtitle: Text(l10n.authorUpdatesDesc),
              value: _authorUpdatesEnabled,
              activeColor: _brandGreen,
              onChanged: (v) {
                setState(() => _authorUpdatesEnabled = v);
                _saveSetting('notif_author_updates', v);
              },
            ),
            SwitchListTile(
              title: Text(l10n.savedContentUpdates),
              subtitle: Text(l10n.savedContentUpdatesDesc),
              value: _savedContentUpdatesEnabled,
              activeColor: _brandGreen,
              onChanged: (v) {
                setState(() => _savedContentUpdatesEnabled = v);
                _saveSetting('notif_saved_updates', v);
              },
            ),
          ],
          Divider(color: dividerColor),
          _sectionTitle(context, l10n.profile),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(l10n.setPassword),
            onTap: () => context.push(RouteNames.setPassword),
          ),
          ListTile(
            leading: const Icon(Icons.block_outlined),
            title: Text(l10n.blockedUsers),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RouteNames.blockedUsers),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.warning),
            title: Text(
              l10n.logout,
              style: const TextStyle(color: AppColors.warning),
            ),
            onTap: () => _confirmLogout(context, ref, l10n),
          ),
          ListTile(
            leading:
                const Icon(Icons.delete_forever, color: AppColors.danger),
            title: Text(
              l10n.deleteAccount,
              style: const TextStyle(color: AppColors.danger),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RouteNames.deleteAccount),
          ),
          Divider(color: dividerColor),
          _sectionTitle(context, l10n.legal),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.terms),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () async {
              final uri = Uri.parse(AppConstants.termsOfServiceUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else if (context.mounted) {
                context.push('${RouteNames.legal}/terms');
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacy),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () async {
              final uri = Uri.parse(AppConstants.privacyPolicyUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else if (context.mounted) {
                context.push('${RouteNames.legal}/privacy');
              }
            },
          ),
          Divider(color: dividerColor),
          _sectionTitle(context, l10n.about),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.appName),
            subtitle: Text('${l10n.version} ${AppConstants.appVersion}'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logout),
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AuthService().signOut();
    if (context.mounted) context.go(RouteNames.welcome);
  }
}