// File: lib/features/admin/presentation/screens/admin_links_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/dynamic_link_model.dart';
import '../../../../core/theme/app_colors.dart';

class AdminLinksScreen extends StatefulWidget {
  const AdminLinksScreen({super.key});

  @override
  State<AdminLinksScreen> createState() => _AdminLinksScreenState();
}

class _AdminLinksScreenState extends State<AdminLinksScreen> {
  final _labelCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  List<DynamicLinkModel> _links = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await Supabase.instance.client
          .from('dynamic_links')
          .select()
          .order('created_at');
      if (!mounted) return;
      setState(() {
        _links = (data as List)
            .map((e) => DynamicLinkModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        _loading = false;
      });
    } catch (e) {
      debugPrint('ADMIN_LINKS_LOAD_FAILED: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addLink() async {
    final label = _labelCtrl.text.trim();
    final url = _urlCtrl.text.trim();
    if (label.isEmpty || url.isEmpty) return;
    setState(() => _saving = true);
    try {
      await Supabase.instance.client.from('dynamic_links').insert({
        'label': label,
        'url': url,
        'is_active': true,
      });
      _labelCtrl.clear();
      _urlCtrl.clear();
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteLink(String id) async {
    try {
      await Supabase.instance.client.from('dynamic_links').delete().eq('id', id);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final primaryText = isDark ? AppColors.darkText : AppColors.lightText;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(l10n.t('dynamicLinks')),
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _labelCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.t('linkLabel'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _urlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _addLink,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.t('addLink')),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _links.isEmpty
                    ? Center(child: Text(l10n.t('noLinksYet')))
                    : ListView.builder(
                        itemCount: _links.length,
                        itemBuilder: (_, i) {
                          final link = _links[i];
                          return ListTile(
                            title: Text(link.label),
                            subtitle: Text(link.url),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _deleteLink(link.id),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
