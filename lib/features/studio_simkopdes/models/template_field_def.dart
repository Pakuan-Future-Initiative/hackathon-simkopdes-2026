/// Posisi sebuah field di atas kanvas SVG (koordinat sama dengan viewBox
/// SVG-nya), dipakai untuk menempatkan tombol edit langsung di preview.
///
/// Untuk field teks, `x`/`y` adalah titik anchor teks di SVG (sama seperti
/// atribut `x`/`y` pada elemen `<text>`), dan `anchor` menentukan perataan
/// (`start`/`middle`/`end`, default `start`). Untuk field gambar, `x`/`y`
/// adalah pojok kiri-atas kotak foto dan `width`/`height` ukurannya — sama
/// seperti atribut pada elemen `<image>`.
class TemplateFieldLayout {
  final double x;
  final double y;
  final double? width;
  final double? height;
  final double? fontSize;
  final String anchor;

  const TemplateFieldLayout({
    required this.x,
    required this.y,
    this.width,
    this.height,
    this.fontSize,
    this.anchor = 'start',
  });

  factory TemplateFieldLayout.fromJson(Map<String, dynamic> json) {
    return TemplateFieldLayout(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      fontSize: (json['font_size'] as num?)?.toDouble(),
      anchor: json['anchor'] as String? ?? 'start',
    );
  }
}

/// Satu definisi field/placeholder dari metadata JSON template (`fields`).
///
/// Berbeda dari `TemplateField` (enum tertutup di `design_template.dart`
/// untuk template mock lama) — ini bentuknya generik/bebas karena tiap
/// template SVG bisa punya placeholder yang berbeda-beda.
class TemplateFieldDef {
  final String key;
  final String label;
  final String placeholder;

  /// kode_tag yang dicocokkan ke `DatabaseTagRepository` (lihat
  /// `assets/data/databasetag.json`). Null atau tidak dikenal repository ->
  /// field ini jadi isian bebas.
  final String? tag;
  final String type;
  final bool isRequired;

  /// Posisi field di kanvas, jika template mendeklarasikannya (`layout` di
  /// JSON). Null berarti field itu belum bisa diedit langsung dari preview
  /// (tetap bisa diisi lewat form seperti biasa).
  final TemplateFieldLayout? layout;

  const TemplateFieldDef({
    required this.key,
    required this.label,
    required this.placeholder,
    this.tag,
    required this.type,
    this.isRequired = false,
    this.layout,
  });

  factory TemplateFieldDef.fromJson(Map<String, dynamic> json) {
    final layoutJson = json['layout'] as Map<String, dynamic>?;
    return TemplateFieldDef(
      key: json['key'] as String,
      label: json['label'] as String,
      placeholder: json['placeholder'] as String? ?? '',
      tag: json['tag'] as String?,
      type: json['type'] as String? ?? 'text',
      isRequired: json['required'] as bool? ?? false,
      layout: layoutJson != null
          ? TemplateFieldLayout.fromJson(layoutJson)
          : null,
    );
  }
}
