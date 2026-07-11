/// Ukuran kanvas asli sebuah template (dari metadata JSON `canvas`).
class TemplateCanvas {
  final int width;
  final int height;
  final String orientation;
  final String outputSizeLabel;

  const TemplateCanvas({
    required this.width,
    required this.height,
    required this.orientation,
    required this.outputSizeLabel,
  });

  /// Rasio lebar/tinggi asli, dipakai agar preview tidak gepeng/terpotong.
  double get aspectRatio => width / height;

  factory TemplateCanvas.fromJson(Map<String, dynamic> json) {
    return TemplateCanvas(
      width: json['width'] as int,
      height: json['height'] as int,
      orientation: json['orientation'] as String? ?? 'portrait',
      outputSizeLabel: json['output_size_label'] as String? ?? '',
    );
  }
}
