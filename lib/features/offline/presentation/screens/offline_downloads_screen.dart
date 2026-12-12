// File: lib/features/offline/presentation/screens/offline_downloads_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/novel_model.dart';
import '../../../../core/models/offline_novel_model.dart';
import '../../../../core/services/offline_service.dart';
import '../../../../core/widgets/empty_view.dart';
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
  bool _loading = true;
  List<OfflineStoryModel> _stories = [];
  List<OfflineNovelModel> _novels = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final s = await _service.getOfflineStories();
    final n = await _service.getOfflineNovels();
    if (!mounted) return;
    setState(() {
      _stories = s;
      _novels = n;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF18191A) : const Color(0xFFFFFFFF);
    final primaryText = isDark ? Colors.white : Colors.black;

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
                        child: Text(l10n.delete),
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
              ? EmptyView(
                  icon: Icons.download_done_outlined,
                  title: l10n.noDownloads,
                  subtitle: l10n.noDownloadsHint,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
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
