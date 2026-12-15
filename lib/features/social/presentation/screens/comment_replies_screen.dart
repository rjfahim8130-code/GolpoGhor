// File: lib/features/social/presentation/screens/comment_replies_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/comment_model.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/comment_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_view.dart';
import '../widgets/comment_tile.dart';

class CommentRepliesScreen extends ConsumerStatefulWidget {
  final CommentModel parentComment;
  final String? ownerId;

  const CommentRepliesScreen({
    super.key,
    required this.parentComment,
    this.ownerId,
  });

  @override
  ConsumerState<CommentRepliesScreen> createState() =>
      _CommentRepliesScreenState();
}

class _CommentRepliesScreenState extends ConsumerState<CommentRepliesScreen> {
  final _service = CommentService();
  final _auth = AuthService();
  final _ctrl = TextEditingController();
  List<CommentModel> _replies = [];
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final allReplies = await _service.getReplies(widget.parentComment.id);
      if (!mounted) return;
      setState(() {
        _replies = allReplies;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final parent = widget.parentComment;
      final name = parent.displayAuthorOr('User');
      if (parent.storyId != null) {
        await _service.addStoryComment(
          storyId: parent.storyId!,
          body: text,
          parentId: parent.id,
          replyToName: name,
          postOwnerId: widget.ownerId,
        );
      } else if (parent.episodeId != null) {
        await _service.addEpisodeComment(
          episodeId: parent.episodeId!,
          body: text,
          parentId: parent.id,
          replyToName: name,
          postOwnerId: widget.ownerId,
        );
      } else if (parent.videoId != null) {
        await _service.addVideoComment(
          videoId: parent.videoId!,
          body: text,
          parentId: parent.id,
          replyToName: name,
          postOwnerId: widget.ownerId,
        );
      }
      _ctrl.clear();
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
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
        title: Text(l10n.t('replies')),
      ),
      body: Column(
        children: [
          CommentTile(
            comment: widget.parentComment,
            myId: _auth.currentUser?.id,
            onLike: () async {
              await _service.toggleCommentLike(widget.parentComment.id);
              if (mounted) setState(() {});
            },
          ),
          Divider(color: secondary.withValues(alpha: 0.3)),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _replies.isEmpty
                    ? Center(
                        child: Text(
                          l10n.t('noReplies'),
                          style: TextStyle(color: secondary),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _replies.length,
                        itemBuilder: (context, index) {
                          final reply = _replies[index];
                          return CommentTile(
                            comment: reply,
                            myId: _auth.currentUser?.id,
                            isReply: true,
                            onLike: () async {
                              await _service.toggleCommentLike(reply.id);
                              _load();
                            },
                          );
                        },
                      ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: l10n.t('writeReply'),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
