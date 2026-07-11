import 'package:flutter/material.dart';

import '../models/canvas_editable_element.dart';
import '../models/design_template.dart';
import '../models/koperasi_profile.dart';

/// Preset gaya teks yang dipetakan dari [CanvasEditableElement.textStyleType].
///
/// [sizeFactor] dikali lebar kanvas agar teks proporsional di semua ukuran
/// layar dan hasil export tetap tajam.
class _TextStyleSpec {
  final double sizeFactor;
  final FontWeight weight;

  /// Sumber warna: 'primary', 'white', 'black', 'grey'.
  final String colorRole;
  final double letterSpacing;
  final bool underline;

  const _TextStyleSpec(
    this.sizeFactor,
    this.weight,
    this.colorRole, {
    this.letterSpacing = 0,
    this.underline = false,
  });
}

/// Satu lapisan dekorasi non-editable + z-index-nya, agar bisa diurutkan
/// bersama elemen editable di [EditableCanvas].
class CanvasDecoration {
  final int z;
  final Widget child;
  const CanvasDecoration(this.z, this.child);
}

/// Pabrik konfigurasi kanvas: daftar elemen editable, data teks awal,
/// dekorasi latar (non-editable), dan resolusi gaya teks per kategori.
///
/// Semua koordinat memakai fraksi 0..1 relatif kanvas. Layout sengaja
/// disederhanakan (grid/positioned) — bukan editor bebas — agar ringan.
class CanvasLayoutFactory {
  const CanvasLayoutFactory._();

  // ---------------------------------------------------------------------------
  // Data teks awal (diambil dari profil Bank Data).
  // ---------------------------------------------------------------------------

  static Map<String, String> initialText(
    TemplateCategory category,
    KoperasiProfile p,
  ) {
    switch (category) {
      case TemplateCategory.poster:
        return {
          'namaKoperasi': p.namaKoperasi.toUpperCase(),
          'namaProduk': p.namaProduk,
          'hargaProduk': p.hargaProduk,
          'deskripsiProduk': p.deskripsiProduk,
          'kontak': '${p.alamat}  •  ${p.telepon}',
        };
      case TemplateCategory.feedInstagram:
        return {
          'namaKoperasi': p.namaKoperasi,
          'namaProduk': p.namaProduk,
          'hargaProduk': p.hargaProduk,
          'deskripsiProduk': p.deskripsiProduk,
        };
      case TemplateCategory.labelProduk:
        return {
          'namaKoperasi': p.namaKoperasi.toUpperCase(),
          'namaProduk': p.namaProduk,
          'hargaProduk': p.hargaProduk,
          'telepon': p.telepon,
        };
      case TemplateCategory.surat:
        return {
          'namaKoperasi': p.namaKoperasi.toUpperCase(),
          'alamat': p.alamat,
          'telepon': 'Telp: ${p.telepon}',
          'tanggal': p.tanggal,
          'judulSurat': 'PENGUMUMAN',
          'isiSurat': p.deskripsiProduk,
          'salam': 'Hormat kami,',
          'ttd': 'Pengurus ${p.namaKoperasi}',
        };
      case TemplateCategory.sertifikat:
        return {
          'judulSertifikat': 'SERTIFIKAT KEANGGOTAAN',
          'namaKoperasi': p.namaKoperasi,
          'labelKepada': 'Diberikan kepada:',
          'namaProduk': p.namaProduk,
          'deskripsiProduk': p.deskripsiProduk,
          'tanggal': p.tanggal,
        };
    }
  }

  // ---------------------------------------------------------------------------
  // Daftar elemen editable per kategori.
  // ---------------------------------------------------------------------------

  static List<CanvasEditableElement> elements(TemplateCategory category) {
    switch (category) {
      case TemplateCategory.poster:
        return [
          _t('poster_nama', 'namaKoperasi',
              0.05, 0.028, 0.90, 0.065,
              style: 'headerWhite', align: TextAlign.center),
          _img('poster_foto1', 0.06, 0.15, 0.43, 0.30, 'Foto 1'),
          _img('poster_foto2', 0.51, 0.15, 0.43, 0.30, 'Foto 2'),
          _t('poster_produk', 'namaProduk', 0.06, 0.50, 0.88, 0.09,
              style: 'title', align: TextAlign.center),
          _t('poster_harga', 'hargaProduk', 0.06, 0.60, 0.88, 0.07,
              style: 'price', align: TextAlign.center),
          _t('poster_deskripsi', 'deskripsiProduk', 0.06, 0.68, 0.88, 0.16,
              style: 'body', align: TextAlign.center, maxLines: 3),
          _t('poster_kontak', 'kontak', 0.06, 0.915, 0.88, 0.06,
              style: 'footerWhite', align: TextAlign.center),
        ];
      case TemplateCategory.feedInstagram:
        return [
          // Foto full-bleed sebagai latar (paling bawah).
          _img('feed_foto', 0.0, 0.0, 1.0, 1.0, 'Foto Utama', z: 0),
          _t('feed_badge', 'namaKoperasi', 0.04, 0.045, 0.6, 0.07,
              style: 'badge', z: 2),
          _t('feed_produk', 'namaProduk', 0.05, 0.70, 0.9, 0.09,
              style: 'titleWhite', z: 2),
          _t('feed_harga', 'hargaProduk', 0.05, 0.80, 0.9, 0.06,
              style: 'priceWhite', z: 2),
          _t('feed_deskripsi', 'deskripsiProduk', 0.05, 0.865, 0.9, 0.10,
              style: 'bodyWhite', maxLines: 2, z: 2),
        ];
      case TemplateCategory.labelProduk:
        return [
          _img('label_foto', 0.05, 0.12, 0.34, 0.76, 'Foto'),
          _t('label_nama', 'namaKoperasi', 0.44, 0.14, 0.51, 0.12,
              style: 'smallPrimary'),
          _t('label_produk', 'namaProduk', 0.44, 0.28, 0.51, 0.20,
              style: 'title', maxLines: 2),
          _t('label_harga', 'hargaProduk', 0.44, 0.52, 0.40, 0.13,
              style: 'priceChip'),
          _t('label_telepon', 'telepon', 0.44, 0.74, 0.51, 0.10,
              style: 'small'),
        ];
      case TemplateCategory.surat:
        return [
          _t('surat_nama', 'namaKoperasi', 0.08, 0.05, 0.84, 0.05,
              style: 'headerPrimary', align: TextAlign.center),
          _t('surat_alamat', 'alamat', 0.08, 0.115, 0.84, 0.035,
              style: 'tiny', align: TextAlign.center),
          _t('surat_telepon', 'telepon', 0.08, 0.155, 0.84, 0.035,
              style: 'tiny', align: TextAlign.center),
          _t('surat_tanggal', 'tanggal', 0.5, 0.245, 0.42, 0.035,
              style: 'small', align: TextAlign.right),
          _t('surat_judul', 'judulSurat', 0.08, 0.31, 0.84, 0.05,
              style: 'sectionUnderline', align: TextAlign.center),
          _t('surat_isi', 'isiSurat', 0.08, 0.39, 0.84, 0.34,
              style: 'body', align: TextAlign.justify, maxLines: 8),
          _t('surat_salam', 'salam', 0.55, 0.78, 0.37, 0.04,
              style: 'small', align: TextAlign.center),
          _t('surat_ttd', 'ttd', 0.55, 0.88, 0.37, 0.06,
              style: 'smallBold', align: TextAlign.center, maxLines: 2),
        ];
      case TemplateCategory.sertifikat:
        return [
          _t('sert_judul', 'judulSertifikat', 0.1, 0.21, 0.8, 0.09,
              style: 'certTitle', align: TextAlign.center),
          _t('sert_nama', 'namaKoperasi', 0.1, 0.31, 0.8, 0.06,
              style: 'small', align: TextAlign.center),
          _t('sert_kepada', 'labelKepada', 0.1, 0.42, 0.8, 0.05,
              style: 'small', align: TextAlign.center),
          _t('sert_penerima', 'namaProduk', 0.1, 0.49, 0.8, 0.11,
              style: 'title', align: TextAlign.center),
          _t('sert_deskripsi', 'deskripsiProduk', 0.1, 0.63, 0.8, 0.12,
              style: 'body', align: TextAlign.center, maxLines: 3),
          _t('sert_tanggal', 'tanggal', 0.1, 0.80, 0.8, 0.05,
              style: 'smallBold', align: TextAlign.center),
        ];
    }
  }

  // ---------------------------------------------------------------------------
  // Dekorasi latar (non-editable). Digambar di belakang elemen.
  // ---------------------------------------------------------------------------

  /// Lapisan dekorasi non-editable beserta [z]-index-nya. EditableCanvas
  /// menggabungkannya dengan elemen editable lalu mengurutkan berdasarkan z,
  /// sehingga (mis.) gradient feed bisa berada di atas foto tapi di bawah teks.
  ///
  /// Konvensi z: -1 = latar paling bawah, 0 = di atas elemen z0 (foto),
  /// 1 = overlay di bawah teks (teks memakai z 2).
  static List<CanvasDecoration> decorations(
    TemplateCategory category,
    Color color,
    Size size,
  ) {
    switch (category) {
      case TemplateCategory.poster:
        return [
          CanvasDecoration(-1, Positioned.fill(child: Container(color: Colors.white))),
          CanvasDecoration(
            0,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: size.height * 0.12,
              child: IgnorePointer(child: Container(color: color)),
            ),
          ),
          CanvasDecoration(
            0,
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: size.height * 0.10,
              child: IgnorePointer(
                child: Container(color: color.withValues(alpha: 0.92)),
              ),
            ),
          ),
        ];
      case TemplateCategory.feedInstagram:
        // Gradient di atas foto (z0) tapi di bawah teks (z2).
        return [
          CanvasDecoration(
            1,
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.65),
                      ],
                      stops: const [0.45, 1],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ];
      case TemplateCategory.labelProduk:
        return [
          CanvasDecoration(-1, Positioned.fill(child: Container(color: Colors.white))),
          CanvasDecoration(
            0,
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: color, width: 3),
                  ),
                ),
              ),
            ),
          ),
        ];
      case TemplateCategory.surat:
        return [
          CanvasDecoration(-1, Positioned.fill(child: Container(color: Colors.white))),
          CanvasDecoration(
            0,
            Positioned(
              left: size.width * 0.08,
              right: size.width * 0.08,
              top: size.height * 0.205,
              child: IgnorePointer(child: Container(height: 2, color: color)),
            ),
          ),
        ];
      case TemplateCategory.sertifikat:
        return [
          CanvasDecoration(-1, Positioned.fill(child: Container(color: color))),
          CanvasDecoration(
            -1,
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
              ),
            ),
          ),
          CanvasDecoration(
            0,
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: const Alignment(0, -0.58),
                  child: Icon(Icons.workspace_premium, size: 40, color: color),
                ),
              ),
            ),
          ),
        ];
    }
  }

  // ---------------------------------------------------------------------------
  // Resolusi gaya teks.
  // ---------------------------------------------------------------------------

  static const Map<String, _TextStyleSpec> _styles = {
    'headerWhite': _TextStyleSpec(0.042, FontWeight.w800, 'white', letterSpacing: 0.5),
    'footerWhite': _TextStyleSpec(0.026, FontWeight.w600, 'white'),
    'headerPrimary': _TextStyleSpec(0.045, FontWeight.w800, 'primary'),
    'title': _TextStyleSpec(0.055, FontWeight.w800, 'primary'),
    'titleWhite': _TextStyleSpec(0.06, FontWeight.w800, 'white'),
    'price': _TextStyleSpec(0.046, FontWeight.w700, 'black'),
    'priceWhite': _TextStyleSpec(0.044, FontWeight.w700, 'white'),
    'priceChip': _TextStyleSpec(0.036, FontWeight.w700, 'white'),
    'body': _TextStyleSpec(0.032, FontWeight.w400, 'grey'),
    'bodyWhite': _TextStyleSpec(0.03, FontWeight.w400, 'white'),
    'badge': _TextStyleSpec(0.032, FontWeight.w700, 'white'),
    'small': _TextStyleSpec(0.028, FontWeight.w400, 'grey'),
    'smallBold': _TextStyleSpec(0.028, FontWeight.w700, 'black'),
    'smallPrimary': _TextStyleSpec(0.026, FontWeight.w700, 'primary', letterSpacing: 0.5),
    'tiny': _TextStyleSpec(0.024, FontWeight.w400, 'black'),
    'sectionUnderline': _TextStyleSpec(0.034, FontWeight.w800, 'black', underline: true),
    'certTitle': _TextStyleSpec(0.05, FontWeight.w800, 'primary', letterSpacing: 1),
  };

  static TextStyle resolveStyle(String? type, Color primary, double canvasWidth) {
    final spec = _styles[type] ?? _styles['body']!;
    Color color;
    switch (spec.colorRole) {
      case 'white':
        color = Colors.white;
        break;
      case 'primary':
        color = primary;
        break;
      case 'grey':
        color = Colors.grey.shade700;
        break;
      case 'black':
      default:
        color = Colors.black87;
    }
    return TextStyle(
      fontSize: (spec.sizeFactor * canvasWidth).clamp(8.0, 64.0),
      fontWeight: spec.weight,
      color: color,
      letterSpacing: spec.letterSpacing,
      height: 1.2,
      decoration: spec.underline ? TextDecoration.underline : TextDecoration.none,
    );
  }

  // ---------------------------------------------------------------------------
  // Helper pembuat elemen.
  // ---------------------------------------------------------------------------

  static CanvasEditableElement _t(
    String id,
    String fieldKey,
    double x,
    double y,
    double w,
    double h, {
    String style = 'body',
    TextAlign align = TextAlign.left,
    int maxLines = 1,
    int z = 1,
  }) {
    return CanvasEditableElement(
      id: id,
      type: CanvasElementType.text,
      fieldKey: fieldKey,
      x: x,
      y: y,
      w: w,
      h: h,
      zIndex: z,
      textStyleType: style,
      textAlign: align,
      maxLines: maxLines,
    );
  }

  static CanvasEditableElement _img(
    String id,
    double x,
    double y,
    double w,
    double h,
    String label, {
    int z = 1,
  }) {
    return CanvasEditableElement(
      id: id,
      type: CanvasElementType.image,
      fieldKey: id,
      x: x,
      y: y,
      w: w,
      h: h,
      zIndex: z,
      imageLabel: label,
    );
  }
}
