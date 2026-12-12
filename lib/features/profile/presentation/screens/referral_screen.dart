// File: lib/features/profile/presentation/screens/referral_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cached_avatar.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/loading_view.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _referrals = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      final data = await Supabase.instance.client
          .from('referrals')
          .select(
            'created_at, profiles:referred_id(id, full_name, avatar_url)',
          )
          .eq('referrer_id', uid)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _referrals = List<Map<String, dynamic>>.from(data as List);
        _loading = false;
      });
    } catch (e) {
      debugPrint('REFERRAL_LIST_FAILED: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final primaryText = isDark ? AppColors.darkText : AppColors.lightText;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
        title: Text(l10n.t('referralSystem')),
      ),
      body: _loading
          ? const LoadingView()
          : _referrals.isEmpty
              ? EmptyView(
                  icon: Icons.people_outline,
                  title: l10n.t('noReferralsYet'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _referrals.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, i) {
                    final r = _referrals[i];
                    final profile = r['profiles'];
                    if (profile is! Map) return const SizedBox.shrink();
                    final map = Map<String, dynamic>.from(profile);
                    final id = map['id']?.toString() ?? '';
                    final name = map['full_name']?.toString() ?? 'User';
                    final avatar = map['avatar_url']?.toString();
                    final created = r['created_at']?.toString().split('T').first ?? '';

                    return ListTile(
                      leading: CachedAvatar(
                        userId: id,
                        imageUrl: avatar,
                        name: name,
                      ),
                      title: Text(name, style: TextStyle(color: primaryText)),
                      subtitle: Text(
                        created,
                        style: TextStyle(fontSize: 12, color: secondary),
                      ),
                    );
                  },
                ),
    );
  }
}
