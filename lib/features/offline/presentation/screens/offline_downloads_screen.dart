// File: lib/features/offline/presentation/screens/offline_downloads_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/novel_model.dart';
import '../../../../core/models/offline_novel_model.dart';
import '../../../../core/services/offline_service.dart';
import '../../../../core/services/reading_history_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../routing/route_names.dart';
import '../../../home/presentation/widgets/novel_card.dart';
import '../../../home/presentation/widgets/story_card.dart';

class OfflineDownloadsScreen extends StatefulWidget {
  const OfflineDownloadsScreen({super.key});

  @override
  State<OfflineDownloadsScreen> createState() => _OfflineDownloadsScreenState();
}

class _OfflineDownloadsScreenState extends State<OfflineDownloadsScreen> {
  final _service = OfflineService();
  final _historyService = ReadingHistoryService();
  bool _loading = true;
  List<OfflineStoryModel> _stories = [];
  List<OfflineNovelModel> _novels = [];
  List<ReadingHistoryItem> _recent = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final s = await _service.getOfflineStories();
    final n = await _service.getOfflineNovels();
    final history = await _historyService.getAll();

    // Offline ids for filtering recent to available offline content
    final offlineStoryIds = s.map((e) => e.id).toSet();
    final offlineEpisodeIds = <String>{};
    for (final novel in n) {
      for (final ep in novel.episodes) {
        offlineEpisodeIds.add(ep.id);
        offlineEpisodeIds.add('ep_${ep.id}');
      }
    }

    final recentOffline = history.where((h) {
      if (h.kind == 'story') return offlineStoryIds.contains(h.id);
      if (h.kind == 'episode') {
        return offlineEpisodeIds.contains(h.id) ||
            offlineEpisodeIds.contains(h.id.replaceFirst('ep_', ''));
      }
      return false;
    }).toList();

    if (!mounted) return;
    setState(() {
      _stories = s;
      _novels = n;
      _recent = recentOffline;
      _loading = false;
    });
  }

  void _openRecent(ReadingHistoryItem item) {
    if (item.kind == 'episode') {
      final epId =
          item.id.startsWith('ep_') ? item.id.substring(3) : item.id;
      // Prefer offline reader route
      context.push('${RouteNames.offlineReader}/$epId');
    } else {
      context.push('${RouteNames.offlineReader}/${item.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF18191A) : const Color(0xFFFFFFFF);
    final primaryText = isDark ? Colors.white : Colors.black;
    final secondary = isDark ? const Color(0xFFB0B3B8) : const Color(0xFF65676B);
    final cardBg = isDark ? const Color(0xFF242526) : const Color(0xFFFFFFFF);
    final border = isDark ? const Color(0xFF3E4042) : const Color(0xFFE4E6EB);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
        title: Text(l10n.offline),
        actions: [
          if (_stories.isNotEmpty || _novels.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.delete),
                    content: Text(l10n.cannotUndoLong),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l10n.delete,
                            style: const TextStyle(color: Color(0xFFE41E3F))),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await _service.clearAll();
                  await _load();
                }
              },
            ),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : (_stories.isEmpty && _novels.isEmpty)
              ? EmptyState(
                  icon: Icons.download_outlined,
                  title: l10n.noData,
                  subtitle: l10n.noDownloadsHint,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      // ── Recent (offline-available only) ──
                      if (_recent.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Text(
                            l10n.recent,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ),
                        ..._recent.take(10).map((item) {
                          final pct = item.progressPercent;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Material(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _openRecent(item),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: border),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          item.kind == 'episode'
                                              ? Icons.menu_book_outlined
                                              : Icons.article_outlined,
                                          color: AppColors.primary,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                                color: primaryText,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: item.progress
                                                    .clamp(0.0, 1.0),
                                                minHeight: 4,
                                                backgroundColor: AppColors
                                                    .primary
                                                    .withValues(alpha: 0.15),
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              '$pct% · ${TimeAgo.of(context, item.lastReadAt)}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: secondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(Icons.chevron_right,
                                          color: secondary),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                      ],

                      if (_stories.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            l10n.story,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ),
                        ..._stories.map(
                          (s) => StoryCard(
                            story: s.toStoryModel(),
                            onTap: () => context.push(
                              '${RouteNames.offlineReader}/${s.id}',
                            ),
                          ),
                        ),
                      ],
                      if (_novels.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            l10n.novel,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ),
                        ..._novels.map(
                          (n) => NovelCard(
                            novel: NovelModel(
                              id: n.id,
                              authorId: '',
                              title: n.title,
                              description: n.description,
                              authorName: n.authorName,
                              coverUrl: n.coverUrl,
                              publicCode: n.publicCode,
                              episodeCount: n.episodes.length,
                              createdAt: DateTime.now(),
                            ),
                            onTap: () => context.push(
                              '${RouteNames.offlineNovelDetails}/${n.id}',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}
