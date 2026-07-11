import 'package:flutter/material.dart';

import '../models/shape_asset.dart';
import 'custom_shape_loader.dart';

/// Daftar shape awal untuk builder. Ukuran fraksi (0..1) dari lebar/tinggi
/// kanvas — bebas (bukan grid), jadi berlaku proporsional di preset apa pun.
class ShapeAssetData {
  const ShapeAssetData._();

  static const List<ShapeAsset> shapes = [
    ShapeAsset(
      id: 'header_block',
      name: 'Header block',
      icon: Icons.horizontal_split,
      defaultW: 1.0,
      defaultH: 0.118,
      minW: 0.333,
      minH: 0.059,
      maxW: 1.0,
      maxH: 0.235,
    ),
    ShapeAsset(
      id: 'footer_block',
      name: 'Footer block',
      icon: Icons.horizontal_split_outlined,
      defaultW: 1.0,
      defaultH: 0.118,
      minW: 0.333,
      minH: 0.059,
      maxW: 1.0,
      maxH: 0.235,
    ),
    ShapeAsset(
      id: 'rounded_rectangle',
      name: 'Rounded rectangle',
      icon: Icons.rectangle_outlined,
      defaultW: 0.5,
      defaultH: 0.235,
      minW: 0.167,
      minH: 0.118,
      maxW: 1.0,
      maxH: 0.706,
    ),
    ShapeAsset(
      id: 'circle_badge',
      name: 'Circle badge',
      icon: Icons.circle_outlined,
      defaultW: 0.25,
      defaultH: 0.176,
      minW: 0.083,
      minH: 0.059,
      maxW: 0.5,
      maxH: 0.353,
    ),
    ShapeAsset(
      id: 'price_badge',
      name: 'Price badge',
      icon: Icons.sell_outlined,
      defaultW: 0.333,
      defaultH: 0.118,
      minW: 0.167,
      minH: 0.059,
      maxW: 0.667,
      maxH: 0.235,
    ),
    ShapeAsset(
      id: 'divider',
      name: 'Divider',
      icon: Icons.horizontal_rule,
      defaultW: 1.0,
      defaultH: 0.059,
      minW: 0.167,
      minH: 0.02,
      maxW: 1.0,
      maxH: 0.059,
    ),
    ShapeAsset(
      id: 'product_frame',
      name: 'Product frame',
      icon: Icons.crop_original,
      defaultW: 0.5,
      defaultH: 0.353,
      minW: 0.167,
      minH: 0.118,
      maxW: 1.0,
      maxH: 1.0,
    ),
    ShapeAsset(
      id: 'product_grid_4',
      name: '4 product grid frame',
      icon: Icons.grid_view,
      defaultW: 1.0,
      defaultH: 0.471,
      minW: 0.5,
      minH: 0.353,
      maxW: 1.0,
      maxH: 1.0,
    ),
    ShapeAsset(
      id: 'text_box',
      name: 'Text box',
      icon: Icons.text_fields,
      defaultW: 0.5,
      defaultH: 0.118,
      minW: 0.167,
      minH: 0.059,
      maxW: 1.0,
      maxH: 0.353,
    ),
    ShapeAsset(
      id: 'logo_area',
      name: 'Logo area',
      icon: Icons.branding_watermark_outlined,
      defaultW: 0.25,
      defaultH: 0.176,
      minW: 0.167,
      minH: 0.118,
      maxW: 0.5,
      maxH: 0.353,
    ),
  ];

  /// Shape hasil scan folder `assets/shapes/` (lihat [CustomShapeLoader]) —
  /// diisi lewat [loadCustomShapes] sekali saat startup aplikasi.
  static List<ShapeAsset> custom = [];

  /// Gabungan shape bawaan + shape custom — inilah yang dipakai [ShapeStoreSheet]
  /// supaya keduanya tampil di satu grid yang sama.
  static List<ShapeAsset> get all => [...shapes, ...custom];

  /// Scan `assets/shapes/` dan isi [custom]. Dipanggil sekali di `main()`
  /// sebelum `runApp` supaya menu Shape langsung lengkap saat builder dibuka.
  static Future<void> loadCustomShapes() async {
    try {
      custom = await CustomShapeLoader.load();
    } catch (_) {
      custom = [];
    }
  }

  static ShapeAsset? byId(String id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }
}
