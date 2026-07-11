import 'package:flutter/material.dart';

import '../data/design_repository.dart';
import '../data/mock_template_data.dart';
import '../models/asset_design_template.dart';
import '../models/design_template.dart';
import '../models/saved_design.dart';
import '../services/template_asset_loader.dart';
import '../utils/template_accent.dart';
import '../widgets/asset_template_card.dart';
import '../widgets/saved_design_card.dart';
import '../widgets/template_document_tile.dart';
import 'asset_template_detail_page.dart';
import 'saved_design_detail_page.dart';
import 'template_detail_page.dart';

/// Isi grid katalog visual: desain buatan sendiri + template aset bawaan.
class _VisualCatalogData {
  final List<SavedDesign> customDesigns;
  final List<AssetDesignTemplate> assetTemplates;

  const _VisualCatalogData(this.customDesigns, this.assetTemplates);

  int get total => customDesigns.length + assetTemplates.length;
}

/// Katalog template.
///
/// - Kategori Surat: dokumen, bukan desain visual. Tetap tampil sebagai list
///   sederhana dari data mock (belum ada sistem file untuk dokumen).
/// - Kategori visual (Poster, Sosial Media, Label Produk, Sertifikat): grid
///   Pinterest yang dimuat dari template SVG+JSON+PNG di
///   `assets/templates/` lewat [TemplateAssetLoader]. Menambah template baru
///   cukup mendaftarkan path JSON-nya di service tersebut.
class TemplateCatalogPage extends StatefulWidget {
  /// Jika null, tampilkan seluruh template visual yang tersedia.
  final TemplateCategory? category;

  const TemplateCatalogPage({super.key, this.category});

  @override
  State<TemplateCatalogPage> createState() => _TemplateCatalogPageState();
}

class _TemplateCatalogPageState extends State<TemplateCatalogPage> {
  static const TemplateAssetLoader _assetLoader = TemplateAssetLoader();

  late Future<_VisualCatalogData> _visualFuture;

  bool get _isDocumentCategory => widget.category == TemplateCategory.surat;

  /// Accent AppBar mengikuti kategori yang sedang dibuka.
  Color get _accent => widget.category == null
      ? kDefaultAccent
      : accentForCategory(widget.category!);

  @override
  void initState() {
    super.initState();
    _visualFuture = _loadVisual();
  }

  Future<_VisualCatalogData> _loadVisual() async {
    final assets = widget.category == null
        ? await _assetLoader.loadAll()
        : await _assetLoader.loadByCategory(widget.category!);
    final repo = DesignRepositoryHolder.instance;
    final custom = widget.category == null
        ? await repo.getAllDesigns()
        : await repo.getDesignsByCategory(widget.category!.name);
    return _VisualCatalogData(custom, assets);
  }

  void _reloadVisual() {
    setState(() => _visualFuture = _loadVisual());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.category?.label ?? 'Semua Template',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _isDocumentCategory ? _buildDocumentList() : _buildVisualGrid(),
    );
  }

  Widget _buildDocumentList() {
    final templates = MockTemplateData.byCategory(TemplateCategory.surat);

    if (templates.isEmpty) {
      return const Center(child: Text('Belum ada template.'));
    }

    return _catalogScaffold(
      count: templates.length,
      child: ListView.separated(
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final t = templates[index];
          return TemplateDocumentTile(
            template: t,
            onTap: () => _openMockDetail(t),
          );
        },
      ),
    );
  }

  Widget _buildVisualGrid() {
    return FutureBuilder<_VisualCatalogData>(
      future: _visualFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data;
        if (data == null || data.total == 0) {
          return const Center(child: Text('Belum ada template.'));
        }

        final custom = data.customDesigns;
        final assets = data.assetTemplates;

        return _catalogScaffold(
          count: data.total,
          child: GridView.builder(
            itemCount: data.total,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.74,
            ),
            itemBuilder: (context, index) {
              // Desain buatan sendiri tampil lebih dulu.
              if (index < custom.length) {
                final d = custom[index];
                return SavedDesignCard(
                  design: d,
                  onTap: () => _openSavedDesign(d),
                );
              }
              final t = assets[index - custom.length];
              return AssetTemplateCard(
                template: t,
                onTap: () => _openAssetDetail(t),
              );
            },
          ),
        );
      },
    );
  }

  Widget _catalogScaffold({required int count, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count template tersedia',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),
          Expanded(child: child),
        ],
      ),
    );
  }

  void _openMockDetail(DesignTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TemplateDetailPage(template: template),
      ),
    );
  }

  void _openAssetDetail(AssetDesignTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssetTemplateDetailPage(template: template),
      ),
    );
  }

  Future<void> _openSavedDesign(SavedDesign design) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SavedDesignDetailPage(design: design),
      ),
    );
    // Kembali dengan perubahan (mis. dihapus) -> muat ulang katalog.
    if (changed == true) _reloadVisual();
  }
}
