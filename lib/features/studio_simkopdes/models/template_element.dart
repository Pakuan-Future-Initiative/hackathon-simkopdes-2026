/// Jenis elemen pada builder template kustom.
enum TemplateElementType { shape, textPlaceholder, imagePlaceholder }

extension TemplateElementTypeJson on TemplateElementType {
  String get asJson {
    switch (this) {
      case TemplateElementType.shape:
        return 'shape';
      case TemplateElementType.textPlaceholder:
        return 'textPlaceholder';
      case TemplateElementType.imagePlaceholder:
        return 'imagePlaceholder';
    }
  }
}

/// Satu elemen di atas kanvas.
///
/// Posisi & ukuran adalah *fraksi bebas* (0..1) relatif terhadap kanvas —
/// bukan grid — supaya elemen bisa diletakkan di mana saja dan posisinya
/// selalu sama persis antara kanvas builder dan hasil render (SVG/preview),
/// karena keduanya memakai rumus konversi yang sama (`fraksi * outputWidth`).
class TemplateElement {
  final String id;
  final TemplateElementType type;

  // Posisi & ukuran (fraksi 0..1, mutable agar bisa di-drag/resize bebas).
  double x;
  double y;
  double w;
  double h;
  int zIndex;

  /// Id shape (untuk [TemplateElementType.shape]).
  final String? shapeId;

  /// Kunci metadata yang dipetakan (diisi belakangan lewat form setelah
  /// Simpan — lihat `AssignDesignMetadataPage`, bukan saat menata kanvas).
  String? fieldKey;

  /// Label tampilan elemen. Untuk placeholder teks/gambar, defaultnya diisi
  /// otomatis saat elemen dibuat ("Teks 1", "Gambar 1", dst).
  String? label;

  /// Warna elemen (ARGB int), opsional. Untuk teks, ini adalah warna font.
  int? color;

  /// Ukuran font untuk [TemplateElementType.textPlaceholder], sebagai fraksi
  /// dari lebar kanvas (bukan tinggi box) — supaya ukuran font tetap
  /// proporsional di preset ukuran berapa pun. Null = pakai default.
  double? fontSizeFactor;

  TemplateElement({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.zIndex = 0,
    this.shapeId,
    this.fieldKey,
    this.label,
    this.color,
    this.fontSizeFactor,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.asJson,
        'x': x,
        'y': y,
        'w': w,
        'h': h,
        'zIndex': zIndex,
        if (shapeId != null) 'shapeId': shapeId,
        if (fieldKey != null) 'fieldKey': fieldKey,
        if (label != null) 'label': label,
        if (color != null) 'color': color,
        if (fontSizeFactor != null) 'fontSizeFactor': fontSizeFactor,
      };
}
