// File: lib/features/offline/presentation/screens/offline_novel_details_screen.dart
// ─────────────────────────────────────────────────────

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/offline_novel_model.dart';
import '../../../../core/services/offline_service.dart';
import '../../../../routing/route_names.dart';

class OfflineNovelDetailsScreen extends StatefulWidget {
  final String novelId;
  const OfflineNovelDetailsScreen({super.key, required this.novelId});

  @override
  State<OfflineNovelDetailsScreen> createState() =>
      _OfflineNovelDetailsScreenState();
}

class _OfflineNovelDetailsScreenState extends State<OfflineNovelDetailsScreen> {
  final _service = OfflineService();
  bool _loading = true;
  OfflineNovelModel? _novel;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final n = await _service.getOfflineNovel(widget.novelId);
    if (!mounted) return;
    setState(() {
      _novel = n;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF18191A) : const Color(0xFFFFFFFF);
    final primaryText = isDark ? Colors.white : Colors.black;
    final cardBg = isDark ? const Color(0xFF242526) : Colors.white;
    final border =
        isDark ? const Color(0xFF3E4042) : const Color(0xFFE4E6EB);

    if (_loading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_novel == null) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(backgroundColor: bg, foregroundColor: primaryText),
        body: Center(
          child: Text(
            l10n.novelNotFound,
            style: TextStyle(color: primaryText),
          ),
        ),
      );
    }

    final n = _novel!;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
        title: Text(l10n.novel),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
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
                await _service.removeNovel(n.id);
                if (mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (n.coverUrl != null && n.coverUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: n.coverUrl!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            n.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
          if (n.authorName != null && n.authorName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              n.authorName!,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
          if (n.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              n.description,
              style: TextStyle(fontSize: 14, color: primaryText, height: 1.4),
            ),
          ],
          const Divider(height: 32),
          Text(
            '${l10n.episode} (${n.episodes.length})',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: n.episodes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemBuilder: (context, i) {
              final ep = n.episodes[i];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context.push(
                  '${RouteNames.offlineReader}/${ep.id}?novelId=${n.id}',
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.menu_book,
                        color: Color(0xFF159447),
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ep.title.isNotEmpty
                            ? ep.title
                            : '${l10n.episodeLabel} ${ep.chapterNumber}',
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
