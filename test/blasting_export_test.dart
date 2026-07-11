import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/design_template.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/saved_design.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/saved_design_preview_page.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/template_svg_preview_page.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/template_asset_loader.dart';

void main() {
  testWidgets(
    'Blasting: tombol AppBar -> pilih field Produk -> checklist -> Export '
    'All -> sheet pilih format tampil',
    (tester) async {
      const loader = TemplateAssetLoader();
      final templates = await loader.loadByCategory(TemplateCategory.poster);
      final template = templates.first;

      await tester.binding.setSurfaceSize(const Size(500, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: TemplateSvgPreviewPage(
            template: template,
            initialValues: const {
              'nama_koperasi': 'Koperasi Tani Jaya',
              'kecamatan': 'Cimaung',
              'jenis_usaha': 'Pertanian',
              'kontak': '0812-3456-7890',
              'produk_1': 'Beras Jagabaya',
              'produk_2': 'Gula Aren',
              'produk_3': 'Kopi Cimaung',
              'foto_koperasi': '',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tombol Blasting muncul di AppBar (produk_1 tagged "produk_terpilih",
      // dropdown-eligible di databasetag.json).
      final blastButton = find.byIcon(Icons.dynamic_feed_rounded);
      expect(blastButton, findsOneWidget);

      await tester.tap(blastButton);
      await tester.pumpAndSettle();

      // Sheet 1: pilih field dropdown ("Produk").
      expect(find.text('Blasting Berdasarkan Apa?'), findsOneWidget);
      expect(find.text('Produk'), findsWidgets);
      await tester.tap(find.text('Produk').first);
      await tester.pumpAndSettle();

      // Sheet 2: checklist semua baris produk (termasuk produk baru "Madu
      // Hutan") -> centang 2.
      expect(find.text('Pilih Produk'), findsOneWidget);
      expect(find.text('Beras Jagabaya'), findsOneWidget);
      expect(find.text('Gula Aren'), findsOneWidget);
      expect(find.text('Kopi Cimaung'), findsOneWidget);
      expect(find.text('Madu Hutan'), findsOneWidget);

      await tester.tap(find.text('Beras Jagabaya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gula Aren'));
      await tester.pumpAndSettle();

      expect(find.text('Export All (2)'), findsOneWidget);
      await tester.tap(find.text('Export All (2)'));
      await tester.pumpAndSettle();

      // Sheet format (existing OutputFormatSheet) tampil -> baru dari sini
      // proses capture+tulis file sungguhan berjalan, di luar cakupan test
      // widget ini (screenshot capture nyata butuh runAsync yang tidak
      // presisi diuji lewat interaksi tap berantai seperti ini).
      expect(find.text('Pilih Format Export'), findsOneWidget);
      expect(find.text('Export PNG'), findsOneWidget);
      expect(find.text('Export JPG'), findsOneWidget);
      expect(find.text('Export PDF'), findsOneWidget);
    },
  );

  testWidgets(
    'Blasting juga tersedia di desain hasil Custom Template Builder '
    '(SavedDesignPreviewPage)',
    (tester) async {
      final design = SavedDesign(
        designId: 'design_blast_1',
        name: 'Label Produk Buatanku',
        category: 'poster',
        presetId: 'poster',
        outputWidth: 1000,
        outputHeight: 1000,
        svgContent:
            '<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="1000" '
            'viewBox="0 0 1000 1000">'
            '<rect width="1000" height="1000" fill="#ffffff" fill-opacity="1.000"/>'
            '<text x="500.0" y="200.0" font-family="sans-serif" font-size="55.0" '
            'font-weight="700" text-anchor="middle" fill="#111827">'
            '{{produk_terpilih}}</text>'
            '</svg>',
        textTags: const [
          DesignPlaceholderTag(
            key: 'produk_terpilih',
            label: 'Produk',
            layout: DesignTagLayout(
              x: 500,
              y: 200,
              fontSize: 55,
              anchor: 'middle',
            ),
          ),
        ],
        createdAt: 1,
      );

      await tester.binding.setSurfaceSize(const Size(500, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: SavedDesignPreviewPage(
            design: design,
            initialValues: const {'produk_terpilih': 'Beras Jagabaya'},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final blastButton = find.byIcon(Icons.dynamic_feed_rounded);
      expect(blastButton, findsOneWidget);

      await tester.tap(blastButton);
      await tester.pumpAndSettle();

      expect(find.text('Blasting Berdasarkan Apa?'), findsOneWidget);
      expect(find.text('Produk'), findsWidgets);
      await tester.tap(find.text('Produk').first);
      await tester.pumpAndSettle();

      expect(find.text('Pilih Produk'), findsOneWidget);
      await tester.tap(find.text('Beras Jagabaya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gula Aren'));
      await tester.pumpAndSettle();

      expect(find.text('Export All (2)'), findsOneWidget);
      await tester.tap(find.text('Export All (2)'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Format Export'), findsOneWidget);
    },
  );
}
