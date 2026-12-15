// File: lib/features/home/presentation/screens/home_feed_screen.dart
// ─────────────────────────────────────────────────────

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/episode_model.dart';
import '../../../../core/models/novel_model.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/services/episode_service.dart';
import '../../../../core/services/novel_service.dart';
import '../../../../core/models/announcement_model.dart';
import '../../../../core/services/announcement_service.dart';
import '../../../../core/services/reading_history_service.dart';
import '../../../../core/services/story_service.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../../routing/route_names.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/episode_card.dart';
import '../widgets/novel_card.dart';
import '../widgets/story_card.dart';

class HomeFeedScreen extends ConsumerStatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  ConsumerState<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends ConsumerState<HomeFeedScreen> {
  static const Color _bgLight = Color(0xFFFFFFFF);
  static const Color _bgDark = Color(0xFF18191A);
  static const Color _brandGreen = Color(0xFF159447);

  final _storyService = StoryService();
  final _novelService = NovelService();
  final _episodeService = EpisodeService();
  final _historyService = ReadingHistoryService();
  final _announcementService = AnnouncementService();
  List<AnnouncementModel> _announcements = [];
  final _scroll = ScrollController();

  final List<dynamic> _items = [];
  final List<ReadingHistoryItem> _history = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _offset = 0;
  static const int _limit = 15;
  int _selectedTab = 0; // 0: For You, 1: Popular, 2: Trending, 3: Following

  @override
  void initState() {
    super.initState();
    _load();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 240 &&
        !_loadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _offset = 0;
      _hasMore = true;
    });
    try {
      final anns = await _announcementService.getAnnouncements();
      final history = await _historyService.getAll();

      List<StoryModel> stories;
      List<NovelModel> novels;
      List<EpisodeModel> episodes = [];

      switch (_selectedTab) {
        case 1:
          final results = await Future.wait([
            _storyService.getPopular(limit: _limit),
            _novelService.getPopular(limit: 12),
          ]);
          stories = results[0] as List<StoryModel>;
          novels = results[1] as List<NovelModel>;
          break;
        case 2:
          final results = await Future.wait([
            _storyService.getTrending(limit: _limit),
            _novelService.getTrending(limit: 12),
          ]);
          stories = results[0] as List<StoryModel>;
          novels = results[1] as List<NovelModel>;
          break;
        case 3:
          // Following: only content from authors the user follows
          final results = await Future.wait([
            _storyService.getFollowingFeed(limit: _limit, offset: 0),
            _novelService.getFollowingFeed(limit: 8, offset: 0),
            _episodeService.getFollowingFeed(limit: 10, offset: 0),
          ]);
          stories = results[0] as List<StoryModel>;
          novels = results[1] as List<NovelModel>;
          episodes = results[2] as List<EpisodeModel>;
          break;
        default:
          final results = await Future.wait([
            _storyService.getFeed(limit: _limit, offset: 0),
            _novelService.getFeed(limit: 8, offset: 0),
            _episodeService.getFeed(limit: 10, offset: 0),
          ]);
          stories = results[0] as List<StoryModel>;
          novels = results[1] as List<NovelModel>;
          episodes = results[2] as List<EpisodeModel>;
      }

      final combined = <dynamic>[...stories, ...novels, ...episodes];
      combined.sort((a, b) {
        final DateTime ad = _getCreatedAt(a);
        final DateTime bd = _getCreatedAt(b);
        return bd.compareTo(ad);
      });

      if (!mounted) return;
      setState(() {
        _history.clear();
        _announcements = anns;
        _history.clear();
        if (history.isNotEmpty) {
          _history.add(history.first);
        }
        _items
          ..clear()
          ..addAll(combined);
        _offset = stories.length;
        _hasMore = stories.length >= _limit && _selectedTab == 0;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'loadFailed';
        _loading = false;
      });
    }
  }

  DateTime _getCreatedAt(dynamic item) {
    if (item is StoryModel) return item.createdAt;
    if (item is NovelModel) return item.createdAt;
    if (item is EpisodeModel) return item.createdAt;
    return DateTime.now();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final more = await _storyService.getFeed(
        limit: _limit,
        offset: _offset,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(more);
        _offset += more.length;
        _hasMore = more.length >= _limit;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? _bgDark : _bgLight;
    final primaryText =
        isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final secondary =
        isDark ? const Color(0xFFB0B3B8) : const Color(0xFF65676B);
    final borderColor =
        isDark ? const Color(0xFF3E4042) : const Color(0xFFE4E6EB);

    final l10n = context.l10n;
    final tabs = [
      l10n.t('forYou'),
      l10n.popular,
      l10n.trending,
      l10n.following,
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 44,
        titleSpacing: 8,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
        title: Row(
          children: [
            for (var index = 0; index < tabs.length; index++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_selectedTab == index) return;
                    setState(() => _selectedTab = index);
                    _load();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      tabs[index],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            _selectedTab == index ? _brandGreen : secondary,
                        fontWeight: _selectedTab == index
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, size: 22, color: primaryText),
            tooltip: 'Search stories',
            onPressed: () => context.push(RouteNames.search),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_loading) {
      return const SkeletonList(count: 3);
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.t(_error!)),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: _load,
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final filtered = _items;

    return RefreshIndicator(
      color: _brandGreen,
      onRefresh: _load,
      child: ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: (_announcements.isNotEmpty ? 1 : 0) +
            (_selectedTab == 0 && _history.isNotEmpty ? 1 : 0) +
            (filtered.isEmpty && _selectedTab == 0 && _announcements.isEmpty && _history.isEmpty
                ? 1
                : filtered.length) +
            (_loadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          int adjustedIndex = index;

          // 1) Announcement banner (all tabs)
          if (_announcements.isNotEmpty) {
            if (index == 0) {
              return SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  itemCount: _announcements.length,
                  itemBuilder: (_, i) {
                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 300,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: _announcements[i].imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey.shade300,
                            alignment: Alignment.center,
                            child: const Icon(Icons.campaign),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }
            adjustedIndex -= 1;
          }

          // 2) Single recently-read card (For You only)
          if (_selectedTab == 0 && _history.isNotEmpty) {
            if (adjustedIndex == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.recent,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push(RouteNames.history),
                          child: Text(
                            l10n.viewAll,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _brandGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ContinueReadingCard(item: _history.first),
                  const SizedBox(height: 12),
                ],
              );
            }
            adjustedIndex -= 1;
          }

          if (adjustedIndex >= filtered.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: _brandGreen),
              ),
            );
          }

          final item = filtered[adjustedIndex];
          if (item is StoryModel) {
            return StoryCard(
              story: item,
              onTap: () => context.push('${RouteNames.story}/${item.id}'),
            );
          }
          if (item is NovelModel) {
            return NovelCard(
              novel: item,
              onTap: () => context.push('${RouteNames.novel}/${item.id}'),
            );
          }
          if (item is EpisodeModel) {
            return EpisodeCard(
              episode: item,
              onTap: () =>
                  context.push('${RouteNames.episode}/${item.id}'),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}