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

  test('memuat template Promo Produk untuk kategori Sosial Media', () async {
    const loader = TemplateAssetLoader();
    final templates =
        await loader.loadByCategory(TemplateCategory.feedInstagram);

    expect(templates, hasLength(1));
    final t = templates.first;
    expect(t.templateId, 'poster_produk_promo_ig_story');
    expect(t.templateName, 'Promo Produk (Instagram Story)');
    expect(t.category, TemplateCategory.feedInstagram);
    expect(t.canvas.width, 1080);
    expect(t.canvas.height, 1920);
    expect(
      t.svgAsset,
      'assets/templates/poster_produk_promo_ig_story.svg',
    );
    expect(t.fields, hasLength(7));
    expect(t.fields.map((f) => f.key), contains('produk_terpilih'));
    expect(t.fields.map((f) => f.key), contains('foto_produk'));
  });
}
