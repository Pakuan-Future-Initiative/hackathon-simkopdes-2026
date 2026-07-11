import '../models/design_template.dart' show TemplateCategory;

/// Memetakan preset kanvas builder ke kategori katalog.
///
/// Aturan (dari Create Template Baru):
/// - Poster            -> Poster
/// - Banner Landscape  -> Poster
/// - Sertifikat        -> Sertifikat
/// - Label             -> Label (Label Produk)
/// - IG Feed / IG Story / WA Poster -> Sosial Media (feedInstagram)
TemplateCategory categoryForPresetId(String presetId) {
  switch (presetId) {
    case 'sertifikat':
      return TemplateCategory.sertifikat;
    case 'label':
      return TemplateCategory.labelProduk;
    case 'ig_feed_4_5':
    case 'ig_story_9_16':
    case 'wa_poster':
      return TemplateCategory.feedInstagram;
    case 'poster':
    case 'banner_landscape':
    default:
      return TemplateCategory.poster;
  }
}

/// Kunci kategori (nilai `TemplateCategory.name`) untuk disimpan ke DB.
String categoryKeyForPresetId(String presetId) =>
    categoryForPresetId(presetId).name;

/// Kebalikan dari [categoryKeyForPresetId]: cari [TemplateCategory] dari
/// kunci yang tersimpan di [SavedDesign.category]. Null jika tidak dikenali.
TemplateCategory? categoryForKey(String categoryKey) {
  for (final c in TemplateCategory.values) {
    if (c.name == categoryKey) return c;
  }
  return null;
}

/// Label tampilan kategori dari kuncinya, jatuh ke kunci mentah jika tidak
/// dikenali.
String categoryLabelForKey(String categoryKey) =>
    categoryForKey(categoryKey)?.label ?? categoryKey;
