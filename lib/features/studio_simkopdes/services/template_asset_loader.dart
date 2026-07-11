import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/asset_design_template.dart';
import '../models/design_template.dart';

/// Memuat template visual (SVG + JSON + PNG) dari asset lokal.
///
/// Untuk menambah template baru: taruh file `.svg`, `.json`, dan thumbnail
/// `.png` di `assets/templates/`, lalu daftarkan path JSON-nya di
/// [_templateAssetPaths]. Template otomatis muncul di katalog sesuai
/// `category` pada JSON-nya — tidak perlu mengubah kode halaman lain.
class TemplateAssetLoader {
  const TemplateAssetLoader();

  static const List<String> _templateAssetPaths = [
    'assets/templates/grand_opening_koperasi_a4.json',
    'assets/templates/poster_produk_promo_ig_story.json',
  ];

  Future<List<AssetDesignTemplate>> loadAll() async {
    final templates = <AssetDesignTemplate>[];
    for (final path in _templateAssetPaths) {
      final raw = await rootBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      templates.add(AssetDesignTemplate.fromJson(json));
    }
    return templates;
  }

  Future<List<AssetDesignTemplate>> loadByCategory(
    TemplateCategory category,
  ) async {
    final all = await loadAll();
    return all.where((t) => t.category == category).toList();
  }
}
