import 'package:flutter/material.dart';

import '../models/asset_design_template.dart';
import '../models/design_template.dart';

/// Warna accent default aplikasi (teal SIMKOPDES).
const Color kDefaultAccent = Color(0xFF095666);

/// Sumber tunggal warna accent berdasarkan kategori template.
///
/// Dipakai agar warna AppBar/tombol/border/ikon mengikuti kategori template,
/// bukan di-hardcode per halaman. Menggantikan palette merah lama.
///
/// - Surat / Administratif  -> teal
/// - Poster / Sosial Media (Marketing) -> hijau
/// - Label Produk (Operasional) -> orange
/// - Lainnya -> default teal
Color accentForCategory(TemplateCategory category) {
  switch (category) {
    case TemplateCategory.surat:
      return const Color(0xFF095666); // administratif
    case TemplateCategory.poster:
    case TemplateCategory.feedInstagram:
      return const Color(0xFF095666); // marketing
    case TemplateCategory.labelProduk:
      return const Color(0xFF095666); // operasional
    case TemplateCategory.sertifikat:
      return kDefaultAccent;
  }
}

/// Accent untuk template berbasis asset/SVG.
///
/// Utamakan warna dari model (JSON `theme.primary_color`) bila ada; jika tidak,
/// jatuh ke warna kategori. Tidak ada lagi hardcode per halaman.
Color getTemplateAccent(AssetDesignTemplate template) {
  return template.primaryColor ?? accentForCategory(template.category);
}

/// Accent untuk template mock (berbasis [DesignTemplate]).
///
/// Sengaja memakai warna kategori, bukan `primaryColor` model — nilai lama di
/// mock memakai palette merah yang tidak diinginkan.
Color getMockTemplateAccent(DesignTemplate template) {
  return accentForCategory(template.category);
}

/// Accent dari kunci kategori (nilai `TemplateCategory.name`, mis. `'poster'`).
///
/// Dipakai untuk desain hasil Custom Template Builder ([SavedDesign]), yang
/// menyimpan kategori sebagai String (baris SQLite), bukan enum.
Color accentForCategoryKey(String categoryKey) {
  for (final c in TemplateCategory.values) {
    if (c.name == categoryKey) return accentForCategory(c);
  }
  return kDefaultAccent;
}
