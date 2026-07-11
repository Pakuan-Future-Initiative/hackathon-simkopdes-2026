import 'dart:convert';

/// Posisi tag placeholder di kanvas output (piksel), dipakai untuk overlay
/// edit inline saat preview/generate — semantik sama dengan `TemplateFieldLayout`
/// milik template SVG bawaan (teks: titik anchor + `anchor`; gambar: kotak
/// kiri-atas + ukuran).
class DesignTagLayout {
  final double x;
  final double y;
  final double? width;
  final double? height;
  final double? fontSize;
  final String anchor;

  const DesignTagLayout({
    required this.x,
    required this.y,
    this.width,
    this.height,
    this.fontSize,
    this.anchor = 'start',
  });

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
        if (fontSize != null) 'font_size': fontSize,
        'anchor': anchor,
      };

  factory DesignTagLayout.fromJson(Map<String, dynamic> json) =>
      DesignTagLayout(
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num?)?.toDouble(),
        height: (json['height'] as num?)?.toDouble(),
        fontSize: (json['font_size'] as num?)?.toDouble(),
        anchor: json['anchor'] as String? ?? 'start',
      );
}

/// Satu tag placeholder pada desain tersimpan (nama tag teks/gambar).
///
/// Disimpan agar nanti bisa dipakai saat generate template & mengisi form.
/// [layout] opsional (kosong pada desain lama sebelum fitur ini) — bila ada,
/// dipakai untuk edit inline langsung di kanvas preview.
class DesignPlaceholderTag {
  final String key;
  final String label;
  final DesignTagLayout? layout;

  const DesignPlaceholderTag({
    required this.key,
    required this.label,
    this.layout,
  });

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        if (layout != null) 'layout': layout!.toJson(),
      };

  factory DesignPlaceholderTag.fromJson(Map<String, dynamic> json) =>
      DesignPlaceholderTag(
        key: json['key'] as String,
        label: (json['label'] as String?) ?? json['key'] as String,
        layout: json['layout'] != null
            ? DesignTagLayout.fromJson(json['layout'] as Map<String, dynamic>)
            : null,
      );
}

/// Baris tabel `designs`: hasil simpan dari Custom Template Builder.
///
/// [designId] = primary key. [svgContent] = hasil edit template yang sudah
/// dijadikan SVG (dengan placeholder `{{tag}}`). [textTags]/[imageTags] =
/// kumpulan nama tag placeholder untuk pengisian form saat generate.
class SavedDesign {
  final String designId;
  final String name;

  /// Kategori katalog (nilai enum `TemplateCategory.name`), mis. 'poster'.
  final String category;

  /// Preset kanvas asal, mis. 'banner_landscape'.
  final String presetId;

  final int outputWidth;
  final int outputHeight;
  final String svgContent;
  final List<DesignPlaceholderTag> textTags;
  final List<DesignPlaceholderTag> imageTags;
  final int createdAt;

  const SavedDesign({
    required this.designId,
    required this.name,
    required this.category,
    required this.presetId,
    required this.outputWidth,
    required this.outputHeight,
    required this.svgContent,
    this.textTags = const [],
    this.imageTags = const [],
    required this.createdAt,
  });

  /// Baris SQLite metadata (tags disimpan sebagai JSON string). SENGAJA
  /// TIDAK menyertakan [svgContent] — isinya disimpan terpisah sebagai file
  /// oleh `SqliteDesignRepository` (lihat `DesignSvgFileStore`) supaya baris
  /// tabel `designs` tetap kecil walau SVG-nya besar (background foto/shape
  /// custom), jadi tidak memicu "Row too big to fit into CursorWindow" di
  /// Android saat query katalog per kategori.
  Map<String, dynamic> toMap() => {
        'design_id': designId,
        'name': name,
        'category': category,
        'preset_id': presetId,
        'output_width': outputWidth,
        'output_height': outputHeight,
        'text_tags': jsonEncode(textTags.map((t) => t.toJson()).toList()),
        'image_tags': jsonEncode(imageTags.map((t) => t.toJson()).toList()),
        'created_at': createdAt,
      };

  /// Bangun [SavedDesign] dari baris metadata + [svgContent] yang sudah
  /// dibaca terpisah dari file (lihat [toMap]).
  factory SavedDesign.fromMap(Map<String, dynamic> map,
      {required String svgContent}) {
    List<DesignPlaceholderTag> parseTags(Object? raw) {
      if (raw is! String || raw.isEmpty) return const [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => DesignPlaceholderTag.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return SavedDesign(
      designId: map['design_id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      presetId: map['preset_id'] as String,
      outputWidth: (map['output_width'] as num).toInt(),
      outputHeight: (map['output_height'] as num).toInt(),
      svgContent: svgContent,
      textTags: parseTags(map['text_tags']),
      imageTags: parseTags(map['image_tags']),
      createdAt: (map['created_at'] as num).toInt(),
    );
  }
}
