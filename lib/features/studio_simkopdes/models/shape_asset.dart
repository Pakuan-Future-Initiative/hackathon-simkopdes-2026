import 'package:flutter/material.dart';

/// Aset shape siap pakai untuk builder.
///
/// Ukuran adalah fraksi (0..1) dari lebar/tinggi kanvas — W relatif lebar
/// kanvas, H relatif tinggi kanvas — supaya berlaku bebas di preset ukuran
/// berapa pun tanpa konsep grid.
class ShapeAsset {
  final String id;
  final String name;
  final IconData icon;
  final double defaultW;
  final double defaultH;
  final double minW;
  final double minH;
  final double maxW;
  final double maxH;

  /// Path asset SVG (mis. `assets/shapes/bintang.svg`) untuk shape custom
  /// yang di-drop user ke folder `assets/shapes/` — null untuk shape bawaan
  /// yang hanya digambarkan lewat [icon] + primitif SVG generik.
  final String? svgAssetPath;

  /// Isi mentah file SVG (dibaca sekali saat [svgAssetPath] di-load), dipakai
  /// [DesignSvgBuilder] untuk di-embed sebagai `<image>` data URI di hasil
  /// export supaya artwork asli ikut tampil, bukan cuma kotak generik.
  final String? svgContent;

  bool get isCustomSvg => svgAssetPath != null;

  const ShapeAsset({
    required this.id,
    required this.name,
    required this.icon,
    required this.defaultW,
    required this.defaultH,
    required this.minW,
    required this.minH,
    required this.maxW,
    required this.maxH,
    this.svgAssetPath,
    this.svgContent,
  });
}
