import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/shape_asset.dart';

/// Folder tempat user men-drop file `.svg` custom (lihat
/// `assets/shapes/README.md`). Dideklarasikan sebagai direktori di
/// `pubspec.yaml` sehingga SEMUA file di dalamnya ikut ter-bundle tanpa perlu
/// didaftarkan satu-satu — cukup taruh file baru lalu full-restart aplikasi.
const String kCustomShapesDir = 'assets/shapes/';

/// Memindai [kCustomShapesDir] lewat asset manifest Flutter dan mengubah
/// tiap file `.svg` yang ditemukan jadi [ShapeAsset] siap pakai di
/// [ShapeStoreSheet] — inilah yang membuat shape baru "otomatis" muncul di
/// menu Shape begitu file SVG-nya ditaruh di folder tersebut.
class CustomShapeLoader {
  const CustomShapeLoader._();

  static Future<List<ShapeAsset>> load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths = manifest
        .listAssets()
        .where((p) =>
            p.startsWith(kCustomShapesDir) && p.toLowerCase().endsWith('.svg'))
        .toList()
      ..sort();

    final result = <ShapeAsset>[];
    for (final path in paths) {
      try {
        final content = await rootBundle.loadString(path);
        result.add(_toShapeAsset(path, content));
      } catch (_) {
        // Lewati file yang gagal dibaca/di-parse — shape lain tetap tampil.
      }
    }
    return result;
  }

  static ShapeAsset _toShapeAsset(String path, String svgContent) {
    final fileName = path.split('/').last;
    final baseName = fileName.substring(0, fileName.length - 4); // buang .svg
    final aspect = _aspectRatioOf(svgContent);

    const baseSize = 0.3;
    final defaultW = baseSize;
    final defaultH = aspect != null
        ? (baseSize / aspect).clamp(0.05, 1.0)
        : baseSize;

    return ShapeAsset(
      id: 'custom:$path',
      name: _humanize(baseName),
      icon: Icons.image_outlined,
      svgAssetPath: path,
      svgContent: svgContent,
      defaultW: defaultW,
      defaultH: defaultH,
      minW: 0.05,
      minH: 0.05,
      maxW: 1.0,
      maxH: 1.0,
    );
  }

  static String _humanize(String baseName) {
    final withSpaces = baseName.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (withSpaces.isEmpty) return baseName;
    return withSpaces[0].toUpperCase() + withSpaces.substring(1);
  }

  /// Rasio lebar/tinggi dari `viewBox` (atau `width`/`height`) SVG, dipakai
  /// supaya ukuran default shape di kanvas proporsional dengan artwork
  /// aslinya, bukan selalu dipaksa persegi.
  static double? _aspectRatioOf(String svgText) {
    final viewBox =
        RegExp(r'viewBox="[\s]*([\d.\-]+)[\s,]+([\d.\-]+)[\s,]+([\d.\-]+)[\s,]+([\d.\-]+)')
            .firstMatch(svgText);
    if (viewBox != null) {
      final w = double.tryParse(viewBox.group(3)!);
      final h = double.tryParse(viewBox.group(4)!);
      if (w != null && h != null && h != 0) return w / h;
    }

    final widthAttr = RegExp(r'width="([\d.]+)').firstMatch(svgText);
    final heightAttr = RegExp(r'height="([\d.]+)').firstMatch(svgText);
    if (widthAttr != null && heightAttr != null) {
      final w = double.tryParse(widthAttr.group(1)!);
      final h = double.tryParse(heightAttr.group(1)!);
      if (w != null && h != null && h != 0) return w / h;
    }
    return null;
  }
}
