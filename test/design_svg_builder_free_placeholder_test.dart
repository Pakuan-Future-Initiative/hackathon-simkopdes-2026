import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/canvas_preset.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/template_element.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/design_svg_builder.dart';

void main() {
  const preset = CanvasPreset(
    id: 'poster',
    name: 'Poster',
    aspectRatio: 2480 / 3508,
    outputWidth: 1200,
    outputHeight: 1700,
  );

  test(
    'Placeholder teks/gambar TANPA metadata tetap jadi tag yang bisa diisi '
    'bebas (bukan teks/frame statis)',
    () {
      final elements = [
        TemplateElement(
          id: 'txt_0',
          type: TemplateElementType.textPlaceholder,
          x: 0.1,
          y: 0.05,
          w: 0.5,
          h: 0.1,
          // fieldKey & label sengaja tidak diisi (belum dipetakan metadata).
        ),
        TemplateElement(
          id: 'img_1',
          type: TemplateElementType.imagePlaceholder,
          x: 0.1,
          y: 0.3,
          w: 0.5,
          h: 0.3,
          // fieldKey & label sengaja tidak diisi.
        ),
        // Untuk pembanding: elemen teks yang SUDAH dipetakan ke metadata.
        TemplateElement(
          id: 'txt_2',
          type: TemplateElementType.textPlaceholder,
          x: 0.1,
          y: 0.7,
          w: 0.5,
          h: 0.1,
          fieldKey: 'nama_koperasi',
          label: 'Nama Koperasi',
        ),
      ];

      final tags = DesignSvgBuilder.collectTags(
        elements: elements,
        preset: preset,
      );

      // Placeholder teks bebas: key otomatis dari id elemen, layout terisi
      // (termasuk width, dipakai untuk box edit inline saat preview), label
      // default yang jelas (bukan key mentah).
      expect(tags.textTags, hasLength(2));
      final freeText =
          tags.textTags.firstWhere((t) => t.key == 'custom_txt_0');
      expect(freeText.layout, isNotNull);
      expect(freeText.layout!.width, isNotNull);
      expect(freeText.label, 'Teks Bebas 1');

      final mappedText =
          tags.textTags.firstWhere((t) => t.key == 'nama_koperasi');
      expect(mappedText.label, 'Nama Koperasi');

      // Placeholder gambar bebas: key otomatis, layout terisi (x/y/w/h).
      expect(tags.imageTags, hasLength(1));
      final freeImage = tags.imageTags.single;
      expect(freeImage.key, 'custom_img_1');
      expect(freeImage.label, 'Gambar Bebas 1');
      expect(freeImage.layout, isNotNull);
      expect(freeImage.layout!.width, isNotNull);
      expect(freeImage.layout!.height, isNotNull);

      // SVG yang dihasilkan memuat token yang PERSIS sama dengan key tag di
      // atas, sehingga substitusi saat preview/generate tetap nyambung.
      final svg = DesignSvgBuilder.build(
        elements: elements,
        preset: preset,
        backgroundColor: 0xFFFFFFFF,
      );
      expect(svg, contains('{{custom_txt_0}}'));
      expect(svg, contains('{{custom_img_1}}'));
      expect(svg, contains('{{nama_koperasi}}'));

      // Tidak ada lagi teks statis "Teks" tanpa token (perilaku lama).
      expect(svg, isNot(contains('>Teks<')));
    },
  );

  test('Posisi elemen di kanvas bebas (fraksi) menghasilkan piksel output '
      'yang persis sesuai fraksi x preset.outputWidth/Height', () {
    final elements = [
      TemplateElement(
        id: 'img_0',
        type: TemplateElementType.imagePlaceholder,
        x: 0.25,
        y: 0.4,
        w: 0.3,
        h: 0.2,
      ),
    ];

    final tags = DesignSvgBuilder.collectTags(elements: elements, preset: preset);
    final layout = tags.imageTags.single.layout!;

    expect(layout.x, closeTo(0.25 * preset.outputWidth, 0.001));
    expect(layout.y, closeTo(0.4 * preset.outputHeight, 0.001));
    expect(layout.width, closeTo(0.3 * preset.outputWidth, 0.001));
    expect(layout.height, closeTo(0.2 * preset.outputHeight, 0.001));
  });
}
