import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/design_template.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/template_asset_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('memuat template Grand Opening untuk kategori Poster', () async {
    const loader = TemplateAssetLoader();
    final templates = await loader.loadByCategory(TemplateCategory.poster);

    expect(templates, hasLength(1));
    final t = templates.first;
    expect(t.templateId, 'grand_opening_koperasi_a4');
    expect(t.templateName, 'Poster Grand Opening Koperasi');
    expect(t.category, TemplateCategory.poster);
    expect(t.canvas.width, 1240);
    expect(t.canvas.height, 1754);
    expect(t.canvas.outputSizeLabel, 'A4 Portrait');
    expect(t.svgAsset, 'assets/templates/grand_opening_koperasi_a4.svg');
    expect(
      t.thumbnailAsset,
      'assets/templates/thumbnails/grand_opening_koperasi_a4.png',
    );
    expect(t.fields, hasLength(8));
    expect(t.fields.first.key, 'nama_koperasi');
  });

  test('kategori Sosial Media belum punya template', () async {
    const loader = TemplateAssetLoader();
    final templates =
        await loader.loadByCategory(TemplateCategory.feedInstagram);
    expect(templates, isEmpty);
  });
}
