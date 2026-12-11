// File: lib/features/write/presentation/screens/edit_episode_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/content_block_model.dart';
import '../../../../core/models/episode_model.dart';
import '../../../../core/services/episode_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';

class EditEpisodeScreen extends StatefulWidget {
  final String episodeId;
  const EditEpisodeScreen({super.key, required this.episodeId});

  @override
  State<EditEpisodeScreen> createState() => _EditEpisodeScreenState();
}

class _EditEpisodeScreenState extends State<EditEpisodeScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _episodeService = EpisodeService();

  final List<ContentBlockModel> _blocks = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ep = await _episodeService.getById(widget.episodeId);
      if (ep == null) throw Exception('notFound');
      _titleCtrl.text = ep.title;
      _blocks
        ..clear()
        ..addAll(ep.contentBlocks);
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _commitBody() {
    final t = _bodyCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _blocks.add(ContentBlockModel.body(t));
      _bodyCtrl.clear();
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.enterEpisodeTitle)),
      );
      return;
    }

    final blocks = List<ContentBlockModel>.from(_blocks);
    final leftover = _bodyCtrl.text.trim();
    if (leftover.isNotEmpty) blocks.add(ContentBlockModel.body(leftover));

    setState(() => _saving = true);
    try {
      await _episodeService.updateEpisode(
        episodeId: widget.episodeId,
        title: title,
        contentBlocks: blocks,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.save} ✓')),
      );
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;

    if (_loading) {
      return Scaffold(backgroundColor: bg, body: const LoadingView());
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(),
        body: ErrorView(message: _error!, onRetry: _load),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(l10n.edit),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    l10n.save,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleCtrl,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: l10n.episodeTitle,
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 12),
          if (_blocks.isNotEmpty) ...[
            ...List.generate(_blocks.length, (i) {
              final b = _blocks[i];
              return Card(
                child: ListTile(
                  title: Text(
                    b.isImage ? l10n.image : (b.text ?? ''),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _blocks.removeAt(i)),
                  ),
                ),
              );
            }),
            const Divider(),
          ],
          TextField(
            controller: _bodyCtrl,
            maxLines: 10,
            minLines: 5,
            decoration: InputDecoration(
              hintText: l10n.hintEpisodeBody,
              filled: true,
              fillColor:
                  isDark ? AppColors.darkSurface : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _commitBody,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addPart),
            ),
          ),
        ],
      ),
    );
  }
}
