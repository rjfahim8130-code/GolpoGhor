// File: lib/features/offline/presentation/screens/offline_reader_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/content_block_model.dart';
import '../../../../core/models/offline_novel_model.dart';
import '../../../../core/services/offline_service.dart';
import '../../../../core/services/reading_history_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../reader/presentation/widgets/reader_bottom_bar.dart';
import '../../../reader/presentation/widgets/reader_content.dart';
import '../../../reader/presentation/widgets/reader_watermark.dart';

enum ReaderTheme { light, sepia, dark }

double _globalFontScale = AppConstants.defaultFontScale;
ReaderTheme _globalReaderTheme = ReaderTheme.light;

class OfflineReaderScreen extends StatefulWidget {
  final String itemId;
  final String? novelId;

  const OfflineReaderScreen({
    super.key,
    required this.itemId,
    this.novelId,
  });

  @override
  State<OfflineReaderScreen> createState() => _OfflineReaderScreenState();
}

class _OfflineReaderScreenState extends State<OfflineReaderScreen> {
  static const Color _brandGreen = Color(0xFF159447);
  static const Color _dangerColor = Color(0xFFE41E3F);

  final _service = OfflineService();
  final _historyService = ReadingHistoryService();
  final _scroll = ScrollController();

  OfflineStoryModel? _story;
  OfflineNovelModel? _novel;
  OfflineEpisodeModel? _episode;
  bool _loading = true;
  String? _error;
  double _progress = 0;
  String? _historyId;
  DateTime? _lastProgressSave;
  bool _restoringScroll = false;

  @override
  void initState() {
    super.initState();
    _load();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _persistProgress(force: true);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients || _restoringScroll) return;
    final max = _scroll.position.maxScrollExtent;
    if (max <= 0) {
      if (_progress != 0) setState(() => _progress = 0);
      return;
    }
    final next = (_scroll.offset / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() < 0.001) return;
    setState(() => _progress = next);
    _scheduleProgressSave();
  }

  void _scheduleProgressSave() {
    final now = DateTime.now();
    if (_lastProgressSave != null &&
        now.difference(_lastProgressSave!).inMilliseconds < 600) {
      return;
    }
    _lastProgressSave = now;
    _persistProgress();
  }

  Future<void> _persistProgress({bool force = false}) async {
    final id = _historyId;
    if (id == null) return;
    try {
      await _historyService.updateProgress(id, _progress);
    } catch (_) {}
  }

  Future<void> _recordHistory() async {
    try {
      if (_story != null) {
        _historyId = _story!.id;
        await _historyService.record(
          id: _historyId!,
          title: _story!.title,
          author: _story!.authorName,
          coverUrl: _story!.coverUrl,
          kind: 'story',
          progress: _progress,
        );
      } else if (_episode != null) {
        _historyId = 'ep_${_episode!.id}';
        await _historyService.record(
          id: _historyId!,
          title: _episode!.title.isNotEmpty
              ? _episode!.title
              : 'Episode ${_episode!.chapterNumber}',
          author: _novel?.authorName,
          coverUrl: _novel?.coverUrl,
          kind: 'episode',
          progress: _progress,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _restoreScrollFromHistory();
      });
    } catch (_) {}
  }

  Future<void> _restoreScrollFromHistory() async {
    final id = _historyId;
    if (id == null) return;
    try {
      final item = await _historyService.getById(id);
      if (item == null || item.progress <= 0.01) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!mounted || !_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      if (max <= 0) return;
      _restoringScroll = true;
      _scroll.jumpTo((item.progress * max).clamp(0.0, max));
      setState(() => _progress = item.progress.clamp(0.0, 1.0));
      _restoringScroll = false;
    } catch (_) {
      _restoringScroll = false;
    }
  }


  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (widget.novelId != null && widget.novelId!.isNotEmpty) {
        final n = await _service.getOfflineNovel(widget.novelId!);
        if (n == null) throw Exception('offlineFileNotFound');
        OfflineEpisodeModel? ep;
        for (final e in n.episodes) {
          if (e.id == widget.itemId) {
            ep = e;
            break;
          }
        }
        if (ep == null) throw Exception('offlineFileNotFound');
        if (!mounted) return;
        setState(() {
          _novel = n;
          _episode = ep;
          _loading = false;
        });
        _recordHistory();
      } else {
        // try story first
        final s = await _service.getOfflineStory(widget.itemId);
        if (s != null) {
          if (!mounted) return;
          setState(() {
            _story = s;
            _loading = false;
          });
        _recordHistory();
          return;
        }
        // maybe episode id without novelId query — search all novels
        final novels = await _service.getOfflineNovels();
        for (final n in novels) {
          for (final e in n.episodes) {
            if (e.id == widget.itemId) {
              if (!mounted) return;
              setState(() {
                _novel = n;
                _episode = e;
                _loading = false;
              });
        _recordHistory();
              return;
            }
          }
        }
        throw Exception('offlineFileNotFound');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
        _recordHistory();
    }
  }

  Color get _bgColor {
    switch (_globalReaderTheme) {
      case ReaderTheme.light:
        return const Color(0xFFFFFFFF);
      case ReaderTheme.sepia:
        return AppColors.sepiaBg;
      case ReaderTheme.dark:
        return const Color(0xFF18191A);
    }
  }

  Color get _textColor {
    switch (_globalReaderTheme) {
      case ReaderTheme.light:
        return const Color(0xFF000000);
      case ReaderTheme.sepia:
        return AppColors.sepiaText;
      case ReaderTheme.dark:
        return const Color(0xFFFFFFFF);
    }
  }

  Future<void> _share() async {
    final title = _episode?.title ?? _story?.title ?? '';
    final code = _episode?.publicCode ?? _story?.publicCode;
    final text = code != null && code.isNotEmpty
        ? '$title\n$code'
        : title;
    await Share.share(text);
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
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
            child: Text(l10n.delete, style: const TextStyle(color: _dangerColor)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    if (_story != null) {
      await _service.removeStory(_story!.id);
    } else if (_episode != null && _novel != null) {
      final remaining =
          _novel!.episodes.where((e) => e.id != _episode!.id).toList();
      if (remaining.isEmpty) {
        await _service.removeNovel(_novel!.id);
      } else {
        await _service.saveNovelWithEpisodes(
          novelId: _novel!.id,
          title: _novel!.title,
          description: _novel!.description,
          authorName: _novel!.authorName,
          coverUrl: _novel!.coverUrl,
          publicCode: _novel!.publicCode,
          newEpisodes: remaining,
        );
        // force exact remaining set
        // saveNovelWithEpisodes merges — so write via remove+readd
        await _service.removeNovel(_novel!.id);
        await _service.saveNovelWithEpisodes(
          novelId: _novel!.id,
          title: _novel!.title,
          description: _novel!.description,
          authorName: _novel!.authorName,
          coverUrl: _novel!.coverUrl,
          publicCode: _novel!.publicCode,
          newEpisodes: remaining,
        );
      }
    }
    if (mounted) context.pop();
  }

  void _showFontSheet() {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF242526) : Colors.white;
    final primaryText = isDark ? Colors.white : Colors.black;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.fontSize,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _globalFontScale = (_globalFontScale -
                                      AppConstants.fontScaleStep)
                                  .clamp(
                                AppConstants.minFontScale,
                                AppConstants.maxFontScale,
                              );
                            });
                            setModal(() {});
                          },
                          icon: Icon(Icons.text_decrease, color: primaryText),
                        ),
                        Text(
                          '${(_globalFontScale * 100).round()}%',
                          style: TextStyle(color: primaryText),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _globalFontScale = (_globalFontScale +
                                      AppConstants.fontScaleStep)
                                  .clamp(
                                AppConstants.minFontScale,
                                AppConstants.maxFontScale,
                              );
                            });
                            setModal(() {});
                          },
                          icon: Icon(Icons.text_increase, color: primaryText),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.theme,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final t in ReaderTheme.values)
                          ChoiceChip(
                            label: Text(
                              t == ReaderTheme.light
                                  ? l10n.light
                                  : t == ReaderTheme.dark
                                      ? l10n.dark
                                      : 'Sepia',
                            ),
                            selected: _globalReaderTheme == t,
                            onSelected: (_) {
                              setState(() => _globalReaderTheme = t);
                              setModal(() {});
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bg = _bgColor;
    final textPrimary = _textColor;

    if (_loading) {
      return Scaffold(backgroundColor: bg, body: const LoadingView());
    }
    if (_error != null || (_story == null && _episode == null)) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(backgroundColor: bg),
        body: ErrorView(
          message: l10n.t(_error?.replaceAll('Exception: ', '') ?? 'offlineFileNotFound'),
          onRetry: _load,
        ),
      );
    }

    final itemTitle =
        _episode != null ? _episode!.title : (_story?.title ?? '');
    final blocks = _episode != null
        ? _episode!.contentBlocks
        : (_story?.contentBlocks ?? <ContentBlockModel>[]);
    final headerTitle = _novel?.title ?? l10n.story;

    return Scaffold(
      backgroundColor: bg,
      body: Column(
        children: [
          Material(
            color: _brandGreen,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Text(
                        headerTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.text_fields, color: Colors.white),
                      onPressed: _showFontSheet,
                    ),
                  ],
                ),
              ),
            ),
          ),
          LinearProgressIndicator(
            value: _progress,
            minHeight: 2,
            backgroundColor: bg,
            color: _brandGreen,
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ReaderWatermark.forTheme(
                    isLight: _globalReaderTheme == ReaderTheme.light,
                    isSepia: _globalReaderTheme == ReaderTheme.sepia,
                    isDark: _globalReaderTheme == ReaderTheme.dark,
                  ),
                ),
                ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    Text(
                      itemTitle,
                      style: TextStyle(
                        fontSize: 22 * _globalFontScale,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SelectionContainer.disabled(
                      child: ReaderContent(
                        blocks: blocks,
                        fontScale: _globalFontScale,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ReaderBottomBar(
            items: [
              ReaderBottomBarItem(
                icon: Icons.delete_outline,
                tooltip: l10n.delete,
                onTap: _delete,
              ),
              ReaderBottomBarItem(
                icon: Icons.share_outlined,
                tooltip: l10n.share,
                onTap: _share,
              ),
              ReaderBottomBarItem(
                icon: Icons.text_fields,
                tooltip: l10n.fontSize,
                onTap: _showFontSheet,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
