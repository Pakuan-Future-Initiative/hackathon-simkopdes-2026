import 'package:flutter/material.dart';

/// Kategori template yang tersedia di Studio SIMKOPDES.
enum TemplateCategory {
  poster('Poster', Icons.image_outlined),
  feedInstagram('Sosial Media', Icons.grid_on_outlined),
  labelProduk('Label Produk', Icons.sell_outlined),
  surat('Surat', Icons.description_outlined),
  sertifikat('Sertifikat', Icons.workspace_premium_outlined);

  const TemplateCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Cocokkan label kategori dari metadata JSON (mis. "Poster",
  /// "Sosial Media") ke [TemplateCategory]. Null jika tidak dikenali.
  static TemplateCategory? fromLabel(String label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}

/// Rasio/orientasi kanvas preview. Menentukan bentuk area preview & PDF.
enum CanvasFormat {
  square, // 1080x1080
  landscapeLabel, // 800x500
  a4Portrait, // Surat
  a4Landscape; // Sertifikat

  /// Aspect ratio (width / height) untuk widget preview.
  double get aspectRatio {
    switch (this) {
      case CanvasFormat.square:
        return 1;
      case CanvasFormat.landscapeLabel:
        return 800 / 500;
      case CanvasFormat.a4Portrait:
        return 210 / 297;
      case CanvasFormat.a4Landscape:
        return 297 / 210;
    }
  }
}

/// Definisi sebuah template desain di katalog.
///
/// Template hanya mendeskripsikan *jenis* dan *layout* preview. Data isian
/// (nama koperasi, produk, dsb.) datang dari [KoperasiProfile], sehingga satu
/// template bisa dipakai ulang oleh koperasi mana pun.
class DesignTemplate {
  final String id;
  final String name;
  final TemplateCategory category;
  final String outputSize;
  final CanvasFormat canvasFormat;
  final String description;
  final Color primaryColor;

  /// Field yang akan ditampilkan di form. Nama field mengacu ke properti
  /// [KoperasiProfile] agar auto-fill dari Bank Data bekerja.
  final List<TemplateField> fields;

  /// Apakah template memakai area foto produk.
  final bool usesPhoto;

  const DesignTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.outputSize,
    required this.canvasFormat,
    required this.description,
    required this.primaryColor,
    required this.fields,
    this.usesPhoto = true,
  });
}

/// Metadata satu field input pada form template.
enum TemplateField {
  namaKoperasi('Nama Koperasi'),
  alamat('Alamat Koperasi'),
  telepon('Nomor Telepon'),
  namaProduk('Nama Produk'),
  hargaProduk('Harga Produk'),
  deskripsiProduk('Deskripsi Produk'),
  tanggal('Tanggal'),
  foto('Foto Produk');

  const TemplateField(this.label);

  final String label;
}
