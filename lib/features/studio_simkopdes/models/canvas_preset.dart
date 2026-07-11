/// Preset ukuran kanvas untuk builder template kustom.
///
/// Kanvas builder memakai posisi bebas (fraksi 0..1), bukan grid — jadi
/// preset ini murni soal rasio tampilan editor ([aspectRatio]) dan resolusi
/// output akhir ([outputWidth]/[outputHeight]).
class CanvasPreset {
  final String id;
  final String name;

  /// Rasio lebar/tinggi kanvas untuk tampilan editor.
  final double aspectRatio;

  final int outputWidth;
  final int outputHeight;

  const CanvasPreset({
    required this.id,
    required this.name,
    required this.aspectRatio,
    required this.outputWidth,
    required this.outputHeight,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'aspectRatio': aspectRatio,
        'outputWidth': outputWidth,
        'outputHeight': outputHeight,
      };
}
