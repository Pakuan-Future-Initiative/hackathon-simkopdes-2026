import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:template_simkopdes/features/studio_simkopdes/models/design_template.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/generated_output.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/local_export_service.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/template_asset_loader.dart';

Uint8List _tinyPng() {
  final image = img.Image(width: 4, height: 4);
  img.fill(image, color: img.ColorRgb8(9, 86, 102));
  return img.encodePng(image);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // `flutter test` tidak menjalankan plugin native path_provider_windows
  // sesungguhnya, jadi channel-nya di-mock supaya mengarah ke folder temp
  // sistem — cukup untuk memverifikasi file benar-benar tertulis ke disk.
  final tempDir = Directory.systemTemp.createTempSync('simkopdes_export_test');
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(pathProviderChannel, (call) async {
    if (call.method == 'getApplicationDocumentsDirectory') {
      return tempDir.path;
    }
    return null;
  });

  tearDownAll(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  const exportService = LocalExportService();

  test('exportAssetPng/Jpg/Pdf menulis file untuk AssetDesignTemplate', () async {
    const loader = TemplateAssetLoader();
    final templates = await loader.loadByCategory(TemplateCategory.poster);
    final template = templates.first;
    final bytes = _tinyPng();

    final png = await exportService.exportAssetPng(bytes, template);
    expect(png.format, OutputFormat.png);
    expect(png.templateName, template.templateName);
    expect(File(png.filePath).existsSync(), isTrue);

    final jpg = await exportService.exportAssetJpg(bytes, template);
    expect(jpg.format, OutputFormat.jpg);
    expect(File(jpg.filePath).existsSync(), isTrue);

    final pdf = await exportService.exportAssetPdf(bytes, template);
    expect(pdf.format, OutputFormat.pdf);
    expect(File(pdf.filePath).existsSync(), isTrue);
    // PDF untuk kanvas A4 Portrait harus > 0 byte dan berformat PDF valid.
    expect(File(pdf.filePath).readAsBytesSync().sublist(0, 4), [
      0x25, 0x50, 0x44, 0x46, // "%PDF"
    ]);
  });

  test(
    'exportAssetVariant (Blasting) menghasilkan file terpisah per variantLabel',
    () async {
      const loader = TemplateAssetLoader();
      final templates = await loader.loadByCategory(TemplateCategory.poster);
      final template = templates.first;
      final bytes = _tinyPng();

      final beras = await exportService.exportAssetVariant(
        bytes,
        template,
        OutputFormat.png,
        variantLabel: 'Beras Jagabaya',
      );
      final gulaAren = await exportService.exportAssetVariant(
        bytes,
        template,
        OutputFormat.png,
        variantLabel: 'Gula Aren',
      );

      expect(File(beras.filePath).existsSync(), isTrue);
      expect(File(gulaAren.filePath).existsSync(), isTrue);
      // Nama file berbeda antar variant supaya tidak saling menimpa.
      expect(beras.filePath, isNot(equals(gulaAren.filePath)));
      expect(beras.templateName, contains('Beras Jagabaya'));
      expect(gulaAren.templateName, contains('Gula Aren'));
    },
  );

  test('exportPng (mock DesignTemplate lama) tetap berfungsi', () async {
    const template = DesignTemplate(
      id: 'tpl_test_mock',
      name: 'Template Uji',
      category: TemplateCategory.surat,
      outputSize: 'A4',
      canvasFormat: CanvasFormat.a4Portrait,
      description: 'desc',
      primaryColor: Color(0xFF000000),
      fields: [],
    );
    final bytes = _tinyPng();

    final png = await exportService.exportPng(bytes, template);
    expect(png.templateName, 'Template Uji');
    expect(File(png.filePath).existsSync(), isTrue);
  });
}
