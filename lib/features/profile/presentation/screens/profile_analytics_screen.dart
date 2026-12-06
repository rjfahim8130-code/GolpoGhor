// File: lib/features/profile/presentation/screens/profile_analytics_screen.dart
// ─────────────────────────────────────────────────────
// Per-content analytics: aggregated views/reactions/comments/saves

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/novel_model.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/models/video_model.dart';
import '../../../../core/providers/video_feature_provider.dart';
import '../../../../core/services/novel_service.dart';
import '../../../../core/services/story_service.dart';
import '../../../../core/services/video_service.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../routing/route_names.dart';

class ProfileAnalyticsScreen extends ConsumerStatefulWidget {
  const ProfileAnalyticsScreen({super.key});

  @override
  ConsumerState<ProfileAnalyticsScreen> createState() =>
      _ProfileAnalyticsScreenState();
}

class _ProfileAnalyticsScreenState
    extends ConsumerState<ProfileAnalyticsScreen> {
  static const Color _bgLight = Color(0xFFFFFFFF);
  static const Color _bgDark = Color(0xFF18191A);
  static const Color _cardLight = Color(0xFFFFFFFF);
  static const Color _cardDark = Color(0xFF242526);
  static const Color _borderLight = Color(0xFFE4E6EB);
  static const Color _borderDark = Color(0xFF3E4042);
  static const Color _brandGreen = Color(0xFF159447);

  final _storyService = StoryService();
  final _novelService = NovelService();
  final _videoService = VideoService();

  bool _loading = true;
  String? _error;

  List<StoryModel> _stories = [];
  List<NovelModel> _novels = [];
  List<VideoModel> _videos = [];

  int get _totalViews =>
      _stories.fold<int>(0, (s, e) => s + e.viewCount) +
      _novels.fold<int>(0, (s, e) => s + e.viewCount) +
      _videos.fold<int>(0, (s, e) => s + e.viewCount);

  int get _totalReactions =>
      _stories.fold<int>(0, (s, e) => s + e.reactionCount) +
      _novels.fold<int>(0, (s, e) => s + e.reactionCount) +
      _videos.fold<int>(0, (s, e) => s + e.reactionCount);

  int get _totalComments =>
      _stories.fold<int>(0, (s, e) => s + e.commentCount) +
      _novels.fold<int>(0, (s, e) => s + e.commentCount) +
      _videos.fold<int>(0, (s, e) => s + e.commentCount);

  int get _totalSaves => _videos.fold<int>(0, (s, e) => s + e.saveCount);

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
      final videoOn = ref.read(videoFeatureProvider);
      final results = await Future.wait([
        _storyService.getMyStories(),
        _novelService.getMyNovels(),
        if (videoOn)
          _videoService.getMyVideos()
        else
          Future<List<VideoModel>>.value(const []),
      ]);
      if (!mounted) return;
      setState(() {
        _stories = (results[0] as List<StoryModel>)
            .where((s) => !s.isDraft)
            .toList();
        _novels = (results[1] as List<NovelModel>)
            .where((n) => !n.isDraft)
            .toList();
        _videos = results[2] as List<VideoModel>;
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? _bgDark : _bgLight;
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
        title: Text(l10n.contentAnalytics),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  color: _brandGreen,
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _summaryGrid(l10n, primaryText, secondary),
                      const SizedBox(height: 24),
                      _sectionHeader(l10n.story, primaryText),
                      if (_stories.isEmpty)
                        _emptyRow(l10n.noStoriesYet, secondary)
                      else
                        ..._stories.map(
                          (s) => _contentRow(
                            title: s.title.isEmpty ? l10n.untitled : s.title,
                            views: s.viewCount,
                            reactions: s.reactionCount,
                            comments: s.commentCount,
                            saves: 0,
                            onTap: () => context.push(
                              '${RouteNames.story}/${s.id}',
                            ),
                            primaryText: primaryText,
                            secondary: secondary,
                          ),
                        ),
                      const SizedBox(height: 20),
                      _sectionHeader(l10n.novel, primaryText),
                      if (_novels.isEmpty)
                        _emptyRow(l10n.noNovelsYet, secondary)
                      else
                        ..._novels.map(
                          (n) => _contentRow(
                            title: n.title.isEmpty ? l10n.untitled : n.title,
                            views: n.viewCount,
                            reactions: n.reactionCount,
                            comments: n.commentCount,
                            saves: 0,
                            onTap: () => context.push(
                              '${RouteNames.novel}/${n.id}',
                            ),
                            primaryText: primaryText,
                            secondary: secondary,
                          ),
                        ),
                      if (_videos.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _sectionHeader(l10n.video, primaryText),
                        ..._videos.map(
                          (v) => _contentRow(
                            title: v.displayTitleOr(l10n.video),
                            views: v.viewCount,
                            reactions: v.reactionCount,
                            comments: v.commentCount,
                            saves: v.saveCount,
                            onTap: () => context.push(
                              Uri(
                                path: RouteNames.videos,
                                queryParameters: {'focus': v.id},
                              ).toString(),
                            ),
                            primaryText: primaryText,
                            secondary: secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _sectionHeader(String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _summaryGrid(
    AppLocalizations l10n,
    Color primaryText,
    Color secondary,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.4,
      children: [
        _summaryTile(
          label: l10n.totalViews,
          value: TimeAgo.compactOf(context, _totalViews),
          icon: Icons.remove_red_eye_outlined,
          color: _brandGreen,
          secondary: secondary,
        ),
        _summaryTile(
          label: l10n.totalReactions,
          value: TimeAgo.compactOf(context, _totalReactions),
          icon: Icons.favorite_border,
          color: const Color(0xFFE41E3F),
          secondary: secondary,
        ),
        _summaryTile(
          label: l10n.totalComments,
          value: TimeAgo.compactOf(context, _totalComments),
          icon: Icons.chat_bubble_outline,
          color: const Color(0xFF1976D2),
          secondary: secondary,
        ),
        _summaryTile(
          label: l10n.totalSaves,
          value: TimeAgo.compactOf(context, _totalSaves),
          icon: Icons.bookmark_border,
          color: const Color(0xFFF57C00),
          secondary: secondary,
        ),
      ],
    );
  }

  Widget _summaryTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color secondary,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? _cardDark : _cardLight;
    final borderColor = isDark ? _borderDark : _borderLight;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _contentRow({
    required String title,
    required int views,
    required int reactions,
    required int comments,
    required int saves,
    required VoidCallback onTap,
    required Color primaryText,
    required Color secondary,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? _cardDark : _cardLight;
    final borderColor = isDark ? _borderDark : _borderLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: ListTile(
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: primaryText,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Icon(
                Icons.remove_red_eye_outlined,
                size: 12,
                color: secondary,
              ),
              const SizedBox(width: 3),
              Text(
                TimeAgo.compactOf(context, views),
                style: TextStyle(fontSize: 11, color: secondary),
              ),
              const SizedBox(width: 8),
              Icon(Icons.favorite_border, size: 12, color: secondary),
              const SizedBox(width: 3),
              Text(
                TimeAgo.compactOf(context, reactions),
                style: TextStyle(fontSize: 11, color: secondary),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chat_bubble_outline, size: 12, color: secondary),
              const SizedBox(width: 3),
              Text(
                TimeAgo.compactOf(context, comments),
                style: TextStyle(fontSize: 11, color: secondary),
              ),
              if (saves > 0) ...[
                const SizedBox(width: 8),
                Icon(Icons.bookmark_border, size: 12, color: secondary),
                const SizedBox(width: 3),
                Text(
                  TimeAgo.compactOf(context, saves),
                  style: TextStyle(fontSize: 11, color: secondary),
                ),
              ],
            ],
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: secondary, size: 18),
        onTap: onTap,
      ),
    );
  }

  Widget _emptyRow(String text, Color secondary) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          text,
          style: TextStyle(fontSize: 12, color: secondary),
        ),
      ),
    );
  }
}