import 'package:flutter/material.dart';

import '../models/design_template.dart';

/// Mock katalog template yang "diunggah Kemenkop".
///
/// Untuk MVP daftar template di-hardcode. Ketika katalog online tersedia,
/// ganti [templates] dengan hasil fetch dari API — halaman katalog tidak
/// perlu diubah.
class MockTemplateData {
  const MockTemplateData();

  static const List<DesignTemplate> templates = [
    DesignTemplate(
      id: 'tpl_poster_produk',
      name: 'Poster Produk Koperasi',
      category: TemplateCategory.poster,
      outputSize: '1080 x 1080 px',
      canvasFormat: CanvasFormat.square,
      description:
          'Poster promosi produk unggulan koperasi. Cocok untuk cetak '
          'maupun dibagikan di grup WhatsApp warga desa.',
      primaryColor: Color(0xFF095666),
      usesPhoto: true,
      fields: [
        TemplateField.namaKoperasi,
        TemplateField.namaProduk,
        TemplateField.hargaProduk,
        TemplateField.deskripsiProduk,
        TemplateField.telepon,
        TemplateField.alamat,
        TemplateField.foto,
      ],
    ),
    DesignTemplate(
      id: 'tpl_feed_ig',
      name: 'Feed Instagram Promo',
      category: TemplateCategory.feedInstagram,
      outputSize: '1080 x 1080 px',
      canvasFormat: CanvasFormat.square,
      description:
          'Desain feed Instagram persegi untuk promosi produk koperasi '
          'dengan gaya modern dan bersih.',
      primaryColor: Color(0xFFC62828),
      usesPhoto: true,
      fields: [
        TemplateField.namaKoperasi,
        TemplateField.namaProduk,
        TemplateField.hargaProduk,
        TemplateField.deskripsiProduk,
        TemplateField.foto,
      ],
    ),
    DesignTemplate(
      id: 'tpl_label_produk',
      name: 'Label Produk',
      category: TemplateCategory.labelProduk,
      outputSize: '800 x 500 px',
      canvasFormat: CanvasFormat.landscapeLabel,
      description:
          'Label kemasan produk siap tempel. Menampilkan nama produk, '
          'harga, dan identitas koperasi.',
      primaryColor: Color(0xFFA31515),
      usesPhoto: true,
      fields: [
        TemplateField.namaKoperasi,
        TemplateField.namaProduk,
        TemplateField.hargaProduk,
        TemplateField.telepon,
        TemplateField.foto,
      ],
    ),
    DesignTemplate(
      id: 'tpl_surat_pengumuman',
      name: 'Surat Pengumuman',
      category: TemplateCategory.surat,
      outputSize: 'A4 (210 x 297 mm)',
      canvasFormat: CanvasFormat.a4Portrait,
      description:
          'Surat pengumuman resmi koperasi dengan kop sederhana. Cocok '
          'untuk informasi rapat anggota atau pengumuman kegiatan.',
      primaryColor: Color(0xFF8E1010),
      usesPhoto: false,
      fields: [
        TemplateField.namaKoperasi,
        TemplateField.alamat,
        TemplateField.telepon,
        TemplateField.deskripsiProduk,
        TemplateField.tanggal,
      ],
    ),
    DesignTemplate(
      id: 'tpl_sertifikat_anggota',
      name: 'Sertifikat Anggota',
      category: TemplateCategory.sertifikat,
      outputSize: 'A4 Landscape (297 x 210 mm)',
      canvasFormat: CanvasFormat.a4Landscape,
      description:
          'Sertifikat keanggotaan koperasi dengan bingkai formal. '
          'Nama anggota diisi pada kolom nama produk.',
      primaryColor: Color(0xFF7B0F0F),
      usesPhoto: false,
      fields: [
        TemplateField.namaKoperasi,
        TemplateField.namaProduk,
        TemplateField.deskripsiProduk,
        TemplateField.tanggal,
      ],
    ),
  ];

  /// Semua kategori yang punya minimal satu template.
  static List<TemplateCategory> get categories =>
      TemplateCategory.values.toList();

  /// Filter template berdasarkan kategori.
  static List<DesignTemplate> byCategory(TemplateCategory category) =>
      templates.where((t) => t.category == category).toList();
}
