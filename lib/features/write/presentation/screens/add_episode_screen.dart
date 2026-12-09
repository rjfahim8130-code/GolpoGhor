// File: lib/features/write/presentation/screens/add_episode_screen.dart
// ─────────────────────────────────────────────────────

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/content_block_model.dart';
import '../../../../core/services/episode_service.dart';
import '../../../../core/services/r2_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../routing/route_names.dart';

enum _Preset { heading, body, emphasis, quote }

class AddEpisodeScreen extends StatefulWidget {
  final String novelId;

  const AddEpisodeScreen({super.key, required this.novelId});

  @override
  State<AddEpisodeScreen> createState() => _AddEpisodeScreenState();
}

class _AddEpisodeScreenState extends State<AddEpisodeScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _episodeService = EpisodeService();
  final _storage = R2StorageService();
  final _picker = ImagePicker();

  final List<ContentBlockModel> _blocks = [];
  _Preset _preset = _Preset.body;
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  String _translateError(BuildContext context, Object e) {
    final raw = e.toString();
    final key = raw.replaceAll('Exception: ', '').trim();
    return context.l10n.t(key);
  }

  ContentBlockModel _fromText(String text) {
    switch (_preset) {
      case _Preset.heading:
        return ContentBlockModel.heading(text);
      case _Preset.emphasis:
        return ContentBlockModel.emphasis(text);
      case _Preset.quote:
        return ContentBlockModel.quote(text);
      case _Preset.body:
        return ContentBlockModel.body(text);
    }
  }

  void _commitBody() {
    final t = _bodyCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _blocks.add(_fromText(t));
      _bodyCtrl.clear();
    });
  }

  /// যেকোনো জায়গায় (শুরু/মাঝ/শেষ) ছবি যোগ — content_blocks-এ image block হিসেবে
  Future<void> _pickImage() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (x == null) return;
    setState(() => _loading = true);
    try {
      _commitBody(); // লেখা থাকলে আগে সেভ
      final url = await _storage.uploadImage(
        file: File(x.path),
        folder: 'episodes',
      );
      setState(() => _blocks.add(ContentBlockModel.imageBlock(url)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_translateError(context, e))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
    if (leftover.isNotEmpty) blocks.add(_fromText(leftover));

    if (blocks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.addSomeText)),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final ep = await _episodeService.addEpisode(
        novelId: widget.novelId,
        title: title,
        contentBlocks: blocks,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.episodeAdded)),
      );
      context.go('${RouteNames.episode}/${ep.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_translateError(context, e))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addEpisode),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: Text(
              l10n.publish,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _titleCtrl,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.episodeTitle,
                    border: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 12),

                // যোগ করা অংশ (টেক্সট + ছবি)
                if (_blocks.isNotEmpty) ...[
                  ...List.generate(_blocks.length, (i) {
                    final b = _blocks[i];
                    if (b.isImage) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              CachedNetworkImage(
                                imageUrl: b.imageUrl ?? '',
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Container(
                                  height: 200,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.broken_image),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                  ),
                                  onPressed: () =>
                                      setState(() => _blocks.removeAt(i)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Card(
                      child: ListTile(
                        title: Text(
                          b.text ?? '',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(b.style),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              setState(() => _blocks.removeAt(i)),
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
                    hintText: _hintForPreset(l10n),
                    filled: true,
                    fillColor:
                        isDark ? AppColors.darkSurface : Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                // লাল দাগের জায়গায় — স্পষ্ট "ছবি যোগ করুন" বাটন
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _pickImage,
                  icon: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(l10n.image),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                    foregroundColor: AppColors.primary,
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
          ),
          // নিচের প্রিসেট চিপ বার
          Material(
            elevation: 8,
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    _chip(l10n.blockHeading, _Preset.heading),
                    _chip(l10n.blockBody, _Preset.body),
                    _chip(l10n.blockEmphasis, _Preset.emphasis),
                    _chip(l10n.blockQuote, _Preset.quote),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, _Preset p) {
    final selected = _preset == p;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _preset = p),
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
        labelStyle: TextStyle(
          color: selected ? AppColors.primary : null,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  String _hintForPreset(AppLocalizations l10n) {
    switch (_preset) {
      case _Preset.heading:
        return l10n.hintHeadingShort;
      case _Preset.emphasis:
        return l10n.hintEmphasisShort;
      case _Preset.quote:
        return l10n.hintQuoteShort;
      case _Preset.body:
        return l10n.hintEpisodeBody;
    }
  }
}
