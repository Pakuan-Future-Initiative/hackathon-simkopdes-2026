import 'dart:typed_data';

import '../data/shape_asset_data.dart';
import '../models/canvas_preset.dart';
import '../models/saved_design.dart';
import '../models/template_element.dart';
import '../utils/image_data_uri.dart';

/// Ukuran font default (fraksi dari lebar kanvas) kalau elemen belum
/// mengatur [TemplateElement.fontSizeFactor] sendiri.
const double kDefaultFontSizeFactor = 0.05;

/// Mengubah hasil edit Custom Template Builder menjadi string SVG.
///
/// Posisi elemen adalah fraksi bebas (0..1) — dikonversi ke piksel output
/// preset dengan rumus yang SAMA PERSIS di [build] dan [collectTags] (satu
/// file, mudah dijaga tetap sinkron) supaya posisi hasil render selalu pas
/// dengan posisi di kanvas builder. Placeholder teks/gambar ditulis sebagai
/// token `{{tag}}` sehingga saat generate nanti tinggal disubstitusi.
class DesignSvgBuilder {
  const DesignSvgBuilder._();

  static String build({
    required List<TemplateElement> elements,
    required CanvasPreset preset,
    required int backgroundColor,
    Uint8List? backgroundImage,
  }) {
    final w = preset.outputWidth;
    final h = preset.outputHeight;

    final buffer = StringBuffer()
      ..writeln(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'xmlns:xlink="http://www.w3.org/1999/xlink" '
        'width="$w" height="$h" viewBox="0 0 $w $h">',
      );

    // Latar warna.
    final bg = _color(backgroundColor);
    buffer.writeln(
      '<rect x="0" y="0" width="$w" height="$h" '
      'fill="${bg.hex}" fill-opacity="${bg.opacity}"/>',
    );

    // Latar gambar upload (di-embed sebagai data URI agar SVG mandiri).
    if (backgroundImage != null) {
      final uri = ImageDataUriPicker.bytesToDataUri(backgroundImage);
      buffer.writeln(
        '<image x="0" y="0" width="$w" height="$h" '
        'preserveAspectRatio="xMidYMid slice" xlink:href="$uri"/>',
      );
    }

    final sorted = [...elements]
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

    for (final el in sorted) {
      final x = el.x * w;
      final y = el.y * h;
      final ew = el.w * w;
      final eh = el.h * h;

      switch (el.type) {
        case TemplateElementType.shape:
          buffer.writeln(_shapeSvg(el, x, y, ew, eh));
          break;
        case TemplateElementType.textPlaceholder:
          buffer.writeln(_textSvg(el, x, y, ew, eh, w.toDouble()));
          break;
        case TemplateElementType.imagePlaceholder:
          buffer.writeln(_imageSvg(el, x, y, ew, eh));
          break;
      }
    }

    buffer.writeln('</svg>');
    return buffer.toString();
  }

  /// Kumpulkan tag placeholder unik (per key) beserta posisinya di kanvas
  /// output — dipakai untuk overlay edit inline saat preview/generate.
  ///
  /// SETIAP elemen teks/gambar jadi tag — walau belum dipetakan ke metadata —
  /// supaya tetap bisa diisi/diubah bebas (lihat [_effectiveKey]). Koordinat/
  /// rumus di sini SENGAJA disamakan persis dengan [_textSvg] dan [_imageSvg]
  /// (satu file, mudah dijaga tetap sinkron) agar posisi overlay selalu pas
  /// dengan posisi asli di SVG.
  static ({
    List<DesignPlaceholderTag> textTags,
    List<DesignPlaceholderTag> imageTags,
  }) collectTags({
    required List<TemplateElement> elements,
    required CanvasPreset preset,
  }) {
    final outW = preset.outputWidth.toDouble();
    final outH = preset.outputHeight.toDouble();

    final textTags = <String, DesignPlaceholderTag>{};
    final imageTags = <String, DesignPlaceholderTag>{};
    var freeTextCount = 0;
    var freeImageCount = 0;

    for (final el in elements) {
      if (el.type != TemplateElementType.textPlaceholder &&
          el.type != TemplateElementType.imagePlaceholder) {
        continue; // shape dekoratif, bukan placeholder.
      }

      final key = _effectiveKey(el);
      final x = el.x * outW;
      final y = el.y * outH;
      final w = el.w * outW;
      final h = el.h * outH;

      if (el.type == TemplateElementType.textPlaceholder) {
        final fontSize = _fontSizePx(el, outW);
        final cx = x + w / 2;
        final cy = y + h / 2 + fontSize * 0.34;
        final label = el.label ?? 'Teks Bebas ${++freeTextCount}';
        textTags.putIfAbsent(
          key,
          () => DesignPlaceholderTag(
            key: key,
            label: label,
            layout: DesignTagLayout(
              x: cx,
              y: cy,
              width: w,
              height: h,
              fontSize: fontSize,
              anchor: 'middle',
            ),
          ),
        );
      } else {
        final label = el.label ?? 'Gambar Bebas ${++freeImageCount}';
        imageTags.putIfAbsent(
          key,
          () => DesignPlaceholderTag(
            key: key,
            label: label,
            layout: DesignTagLayout(x: x, y: y, width: w, height: h),
          ),
        );
      }
    }

    return (textTags: textTags.values.toList(), imageTags: imageTags.values.toList());
  }

  // ---------------------------------------------------------------------------

  static String _shapeSvg(
      TemplateElement el, double x, double y, double w, double h) {
    final asset = ShapeAssetData.byId(el.shapeId ?? '');
    if (asset != null && asset.svgContent != null) {
      // Shape custom dari assets/shapes/ — embed lewat <g transform="translate
      // (...) scale(...)"> membungkus konten SVG asli, BUKAN <image> data URI
      // (flutter_svg mendekode <image> lewat jalur raster, jadi SVG-di-dalam
      // -<image> gagal render diam-diam) dan BUKAN <svg> bersarang dengan
      // viewBox sendiri (viewport-scaling elemen <svg> bersarang tidak selalu
      // didukung penuh oleh flutter_svg). translate+scale via <g> adalah fitur
      // dasar SVG yang didukung semua renderer, termasuk versi flutter_svg
      // lama — jadi paling aman untuk dipakai di sini.
      final parsed = _parseSvgBody(asset.svgContent!);
      final scale = (parsed.vbW <= 0 || parsed.vbH <= 0)
          ? 1.0
          : [w / parsed.vbW, h / parsed.vbH].reduce((a, b) => a < b ? a : b);
      final scaledW = parsed.vbW * scale;
      final scaledH = parsed.vbH * scale;
      final offsetX = x + (w - scaledW) / 2;
      final offsetY = y + (h - scaledH) / 2;
      return '<g transform="translate($offsetX,$offsetY) scale($scale)">'
          '${parsed.inner}</g>';
    }

    final c = _color(el.color ?? 0xFF095666);
    final fill = 'fill="${c.hex}" fill-opacity="${c.opacity}"';

    switch (el.shapeId) {
      case 'circle_badge':
        final r = (w < h ? w : h) / 2;
        final cx = x + w / 2;
        final cy = y + h / 2;
        return '<circle cx="$cx" cy="$cy" r="$r" $fill/>';
      case 'divider':
        return '<rect x="$x" y="$y" width="$w" height="$h" $fill/>';
      default:
        final rx = (w < h ? w : h) * 0.08;
        return '<rect x="$x" y="$y" width="$w" height="$h" '
            'rx="${rx.toStringAsFixed(1)}" $fill/>';
    }
  }

  static String _textSvg(
      TemplateElement el, double x, double y, double w, double h, double canvasW) {
    // Selalu jadi token placeholder — dipetakan ke metadata atau tidak, teks
    // tetap bisa diisi/diubah bebas saat preview/form (lihat [_effectiveKey]).
    final token = '{{${_effectiveKey(el)}}}';
    final fontSizePx = _fontSizePx(el, canvasW);
    final cx = x + w / 2;
    final cy = y + h / 2 + fontSizePx * 0.34;
    final c = _color(el.color ?? 0xFF111827);
    return '<text x="${cx.toStringAsFixed(1)}" y="${cy.toStringAsFixed(1)}" '
        'font-family="sans-serif" font-size="${fontSizePx.toStringAsFixed(1)}" '
        'font-weight="700" text-anchor="middle" '
        'fill="${c.hex}">${_escape(token)}</text>';
  }

  static String _imageSvg(
      TemplateElement el, double x, double y, double w, double h) {
    // Selalu jadi token placeholder (lihat [_textSvg]) — frame gambar tetap
    // bisa diisi bebas walau belum dipetakan ke metadata.
    final token = '{{${_effectiveKey(el)}}}';
    final frame = '<rect x="$x" y="$y" width="$w" height="$h" '
        'fill="#F3F4F6" stroke="#9CA3AF" stroke-width="2"/>';
    return '$frame\n<image x="$x" y="$y" width="$w" height="$h" '
        'preserveAspectRatio="xMidYMid slice" xlink:href="$token"/>';
  }

  /// Ukuran font absolut (piksel output) dari [TemplateElement.fontSizeFactor]
  /// (fraksi lebar kanvas), dengan default [kDefaultFontSizeFactor] bila
  /// belum diatur user lewat kontrol ukuran font di builder.
  static double _fontSizePx(TemplateElement el, double canvasW) {
    final factor = el.fontSizeFactor ?? kDefaultFontSizeFactor;
    return (factor * canvasW).clamp(8.0, canvasW);
  }

  /// Key efektif elemen teks/gambar: pakai [TemplateElement.fieldKey] bila
  /// sudah dipetakan ke metadata; kalau belum, buat key otomatis dari
  /// [TemplateElement.id] (unik per desain) supaya elemen tetap jadi
  /// placeholder yang bisa diisi/diubah bebas, bukan teks/frame statis.
  static String _effectiveKey(TemplateElement el) {
    final key = el.fieldKey;
    return (key != null && key.isNotEmpty) ? key : 'custom_${el.id}';
  }

  // ---------------------------------------------------------------------------

  static ({String hex, String opacity}) _color(int argb) {
    final a = (argb >> 24) & 0xFF;
    final r = (argb >> 16) & 0xFF;
    final g = (argb >> 8) & 0xFF;
    final b = argb & 0xFF;
    String two(int v) => v.toRadixString(16).padLeft(2, '0');
    return (
      hex: '#${two(r)}${two(g)}${two(b)}',
      opacity: (a / 255).toStringAsFixed(3),
    );
  }

  /// Ambil isi (child elements) & ukuran `viewBox` (lebar/tinggi asli) dari
  /// SVG mentah, dibuang tag pembuka/penutup `<svg>`-nya, supaya bisa
  /// dibungkus ulang dengan `translate`+`scale` ke posisi elemen di kanvas
  /// builder lewat [_shapeSvg].
  static ({String inner, double vbW, double vbH}) _parseSvgBody(
      String svgText) {
    final openTag = RegExp(r'<svg\b[^>]*>').firstMatch(svgText);
    final closeIndex = svgText.lastIndexOf('</svg>');
    if (openTag == null || closeIndex == -1 || closeIndex < openTag.end) {
      return (inner: svgText, vbW: 100, vbH: 100);
    }

    final header = openTag.group(0)!;
    var vbW = 100.0;
    var vbH = 100.0;
    final vb = RegExp(r'viewBox="([^"]+)"').firstMatch(header);
    if (vb != null) {
      final parts = vb.group(1)!.trim().split(RegExp(r'[\s,]+'));
      if (parts.length == 4) {
        vbW = double.tryParse(parts[2]) ?? vbW;
        vbH = double.tryParse(parts[3]) ?? vbH;
      }
    } else {
      final wA = RegExp(r'width="([\d.]+)').firstMatch(header);
      final hA = RegExp(r'height="([\d.]+)').firstMatch(header);
      if (wA != null && hA != null) {
        vbW = double.tryParse(wA.group(1)!) ?? vbW;
        vbH = double.tryParse(hA.group(1)!) ?? vbH;
      }
    }

    return (
      inner: svgText.substring(openTag.end, closeIndex),
      vbW: vbW,
      vbH: vbH,
    );
  }

  static String _escape(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}
