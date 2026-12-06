// File: lib/features/profile/presentation/screens/blocked_users_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/services/block_service.dart';
import '../../../../core/widgets/cached_avatar.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../routing/route_names.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  static const Color _bgLight = Color(0xFFFFFFFF);
  static const Color _bgDark = Color(0xFF18191A);
  static const Color _borderLight = Color(0xFFE4E6EB);
  static const Color _borderDark = Color(0xFF3E4042);
  static const Color _brandGreen = Color(0xFF159447);
  static const Color _dangerColor = Color(0xFFE41E3F);

  final _service = BlockService();
  List<UserModel> _users = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _service.listBlocked();
      if (!mounted) return;
      setState(() {
        _users = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.loadFailed;
        _loading = false;
      });
    }
  }

  Future<void> _unblock(UserModel user) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.unblock),
        content: Text(user.displayNameOr(l10n.user)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.unblock),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _service.toggleBlock(user.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.userUnblocked)),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? _bgDark : _bgLight;
    final borderColor = isDark ? _borderDark : _borderLight;
    final primaryText =
        isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final secondary =
        isDark ? const Color(0xFFB0B3B8) : const Color(0xFF65676B);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(l10n.blockedUsers),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _users.isEmpty
                  ? EmptyView(
                      icon: Icons.block,
                      title: l10n.noBlockedUsers,
                    )
                  : RefreshIndicator(
                      color: _brandGreen,
                      onRefresh: _load,
                      child: ListView.separated(
                        itemCount: _users.length,
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: borderColor),
                        itemBuilder: (_, i) {
                          final u = _users[i];
                          return ListTile(
                            leading: CachedAvatar(
                              userId: u.id,
                              imageUrl: u.avatarUrl,
                              name: u.displayName,
                              radius: 22,
                              tappable: false,
                            ),
                            title: Text(
                              u.displayNameOr(l10n.user),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                            subtitle: u.hasNickname
                                ? Text(
                                    u.displayNickname,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  )
                                : null,
                            trailing: TextButton(
                              onPressed: () => _unblock(u),
                              child: Text(
                                l10n.unblock,
                                style: const TextStyle(
                                  color: _dangerColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            onTap: () =>
                                context.push('${RouteNames.user}/${u.id}'),
                          );
                        },
                      ),
                    ),
    );
  }
}