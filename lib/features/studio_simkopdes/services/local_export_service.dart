import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/asset_design_template.dart';
import '../models/design_template.dart';
import '../models/generated_output.dart';
import '../models/saved_design.dart';
import '../models/template_canvas.dart';

/// Service export lokal.
///
/// Semua output disimpan di *application documents directory* (bukan server).
/// Input berupa PNG bytes hasil capture preview (canvas mock atau SVG) agar
/// file yang dihasilkan persis sama dengan preview (WYSIWYG). Method di sini
/// tidak terikat satu model template tertentu — mendukung baik template mock
/// lama ([DesignTemplate]) maupun template berbasis SVG/JSON ([AssetDesignTemplate]).
class LocalExportService {
  const LocalExportService();

  /// Nama file unik berbasis timestamp agar tidak saling menimpa.
  String _buildFileName(String id, OutputFormat format) {
    final safe = id.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return 'simkopdes_${safe}_$stamp.${format.extension}';
  }

  Future<Directory> _outputDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/simkopdes_studio');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  // ---------------------------------------------------------------------
  // Template mock lama (DesignTemplate) — dipakai flow Surat.
  // ---------------------------------------------------------------------

  Future<GeneratedOutput> exportPng(
    Uint8List pngBytes,
    DesignTemplate template,
  ) {
    return _exportPngCore(pngBytes, id: template.id, name: template.name);
  }

  Future<GeneratedOutput> exportJpg(
    Uint8List pngBytes,
    DesignTemplate template,
  ) {
    return _exportJpgCore(pngBytes, id: template.id, name: template.name);
  }

  Future<GeneratedOutput> exportPdf(
    Uint8List pngBytes,
    DesignTemplate template,
  ) {
    return _exportPdfCore(
      pngBytes,
      id: template.id,
      name: template.name,
      pageFormat: _pageFormatFromCanvasFormat(template.canvasFormat),
    );
  }

  // ---------------------------------------------------------------------
  // Template berbasis SVG/JSON (AssetDesignTemplate) — semua kategori
  // visual, termasuk yang belum punya SVG/JSON sekarang.
  // ---------------------------------------------------------------------

  Future<GeneratedOutput> exportAssetPng(
    Uint8List pngBytes,
    AssetDesignTemplate template,
  ) {
    return _exportPngCore(
      pngBytes,
      id: template.templateId,
      name: template.templateName,
    );
  }

  Future<GeneratedOutput> exportAssetJpg(
    Uint8List pngBytes,
    AssetDesignTemplate template,
  ) {
    return _exportJpgCore(
      pngBytes,
      id: template.templateId,
      name: template.templateName,
    );
  }

  Future<GeneratedOutput> exportAssetPdf(
    Uint8List pngBytes,
    AssetDesignTemplate template,
  ) {
    return _exportPdfCore(
      pngBytes,
      id: template.templateId,
      name: template.templateName,
      pageFormat: _pageFormatFromCanvas(template.canvas),
    );
  }

  /// Export satu variant hasil "Blasting" (bulk generate per-value dropdown,
  /// lihat `TemplateSvgPreviewPage`) — sama seperti `exportAssetPng/Jpg/Pdf`
  /// tapi id/nama filenya disisipi [variantLabel] supaya tiap file yang
  /// dihasilkan dalam satu batch tidak saling menimpa dan mudah dibedakan.
  Future<GeneratedOutput> exportAssetVariant(
    Uint8List pngBytes,
    AssetDesignTemplate template,
    OutputFormat format, {
    required String variantLabel,
  }) {
    final safeLabel = variantLabel.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
    final id = '${template.templateId}_$safeLabel';
    final name = '${template.templateName} — $variantLabel';
    switch (format) {
      case OutputFormat.png:
        return _exportPngCore(pngBytes, id: id, name: name);
      case OutputFormat.jpg:
        return _exportJpgCore(pngBytes, id: id, name: name);
      case OutputFormat.pdf:
        return _exportPdfCore(
          pngBytes,
          id: id,
          name: name,
          pageFormat: _pageFormatFromCanvas(template.canvas),
        );
    }
  }

  // ---------------------------------------------------------------------
  // Desain hasil Custom Template Builder ([SavedDesign]) — dipersistensi di
  // tabel `designs`, dipakai lewat flow Gunakan Template -> Form -> Preview.
  // ---------------------------------------------------------------------

  Future<GeneratedOutput> exportSavedDesignPng(
    Uint8List pngBytes,
    SavedDesign design,
  ) {
    return _exportPngCore(pngBytes, id: design.designId, name: design.name);
  }

  Future<GeneratedOutput> exportSavedDesignJpg(
    Uint8List pngBytes,
    SavedDesign design,
  ) {
    return _exportJpgCore(pngBytes, id: design.designId, name: design.name);
  }

  Future<GeneratedOutput> exportSavedDesignPdf(
    Uint8List pngBytes,
    SavedDesign design,
  ) {
    return _exportPdfCore(
      pngBytes,
      id: design.designId,
      name: design.name,
      pageFormat: _pageFormatFromDimensions(
        design.outputWidth,
        design.outputHeight,
      ),
    );
  }

  /// Export satu variant hasil "Blasting" untuk desain Custom Template
  /// Builder — sama seperti `exportAssetVariant` tapi untuk [SavedDesign].
  Future<GeneratedOutput> exportSavedDesignVariant(
    Uint8List pngBytes,
    SavedDesign design,
    OutputFormat format, {
    required String variantLabel,
  }) {
    final safeLabel = variantLabel.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
    final id = '${design.designId}_$safeLabel';
    final name = '${design.name} — $variantLabel';
    switch (format) {
      case OutputFormat.png:
        return _exportPngCore(pngBytes, id: id, name: name);
      case OutputFormat.jpg:
        return _exportJpgCore(pngBytes, id: id, name: name);
      case OutputFormat.pdf:
        return _exportPdfCore(
          pngBytes,
          id: id,
          name: name,
          pageFormat: _pageFormatFromDimensions(
            design.outputWidth,
            design.outputHeight,
          ),
        );
    }
  }

  /// Skala proporsional dari rasio lebar/tinggi output, dibatasi maksimum
  /// 200mm di sisi terpanjang — sama seperti fallback [_pageFormatFromCanvas].
  PdfPageFormat _pageFormatFromDimensions(int width, int height) {
    const maxDimensionMm = 200.0;
    final aspect = width / height;
    final widthMm = aspect >= 1 ? maxDimensionMm : maxDimensionMm * aspect;
    final heightMm = aspect >= 1 ? maxDimensionMm / aspect : maxDimensionMm;
    return PdfPageFormat(widthMm * PdfPageFormat.mm, heightMm * PdfPageFormat.mm);
  }

  // ---------------------------------------------------------------------
  // Inti export, tidak tahu-menahu soal model template.
  // ---------------------------------------------------------------------

  Future<GeneratedOutput> _exportPngCore(
    Uint8List pngBytes, {
    required String id,
    required String name,
  }) {
    return _writeBytes(pngBytes, id: id, name: name, format: OutputFormat.png);
  }

  Future<GeneratedOutput> _exportJpgCore(
    Uint8List pngBytes, {
    required String id,
    required String name,
  }) {
    final decoded = img.decodePng(pngBytes);
    if (decoded == null) {
      throw const FormatException('Gagal membaca gambar preview.');
    }
    final jpgBytes = img.encodeJpg(decoded, quality: 92);
    return _writeBytes(jpgBytes, id: id, name: name, format: OutputFormat.jpg);
  }

  Future<GeneratedOutput> _exportPdfCore(
    Uint8List pngBytes, {
    required String id,
    required String name,
    required PdfPageFormat pageFormat,
  }) async {
    final doc = pw.Document();
    final image = pw.MemoryImage(pngBytes);

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(0),
        build: (context) {
          return pw.Center(
            child: pw.Image(image, fit: pw.BoxFit.contain),
          );
        },
      ),
    );

    final bytes = await doc.save();
    return _writeBytes(bytes, id: id, name: name, format: OutputFormat.pdf);
  }

  PdfPageFormat _pageFormatFromCanvasFormat(CanvasFormat format) {
    switch (format) {
      case CanvasFormat.a4Portrait:
        return PdfPageFormat.a4;
      case CanvasFormat.a4Landscape:
        return PdfPageFormat.a4.landscape;
      case CanvasFormat.square:
        return const PdfPageFormat(
          200 * PdfPageFormat.mm,
          200 * PdfPageFormat.mm,
        );
      case CanvasFormat.landscapeLabel:
        return const PdfPageFormat(
          200 * PdfPageFormat.mm,
          125 * PdfPageFormat.mm,
        );
    }
  }

  /// Tentukan ukuran halaman PDF dari kanvas template SVG/JSON secara
  /// generik — dipakai lintas kategori, termasuk yang belum ada asetnya.
  PdfPageFormat _pageFormatFromCanvas(TemplateCanvas canvas) {
    final label = canvas.outputSizeLabel.toLowerCase();
    final isLandscape = canvas.orientation.toLowerCase() == 'landscape';

    if (label.contains('a4')) {
      return isLandscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;
    }

    // Fallback: skalakan proporsional dari rasio kanvas asli, dibatasi
    // maksimum 200mm di sisi terpanjang.
    const maxDimensionMm = 200.0;
    final aspect = canvas.aspectRatio;
    final widthMm = aspect >= 1 ? maxDimensionMm : maxDimensionMm * aspect;
    final heightMm = aspect >= 1 ? maxDimensionMm / aspect : maxDimensionMm;
    return PdfPageFormat(widthMm * PdfPageFormat.mm, heightMm * PdfPageFormat.mm);
  }

  Future<GeneratedOutput> _writeBytes(
    List<int> bytes, {
    required String id,
    required String name,
    required OutputFormat format,
  }) async {
    final dir = await _outputDir();
    final fileName = _buildFileName(id, format);
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    return GeneratedOutput(
      filePath: file.path,
      fileName: fileName,
      format: format,
      templateName: name,
      createdAt: DateTime.now(),
    );
  }
}
