import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/design_template.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/template_svg_preview_page.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/template_asset_loader.dart';

void main() {
  testWidgets(
    'TemplateSvgPreviewPage merender SVG dengan placeholder ter-substitusi '
    'termasuk teks yang mengandung karakter XML khusus (&)',
    (tester) async {
      const loader = TemplateAssetLoader();
      final templates = await loader.loadByCategory(TemplateCategory.poster);
      final template = templates.first;

      await tester.pumpWidget(
        MaterialApp(
          home: TemplateSvgPreviewPage(
            template: template,
            initialValues: const {
              'nama_koperasi': 'Koperasi Tani & Nelayan Jaya',
              'kecamatan': 'Cibinong',
              'jenis_usaha': 'Perdagangan & Jasa',
              'kontak': '0812-3456-7890',
              'produk_1': 'Beras Premium',
              'produk_2': 'Minyak Goreng',
              'produk_3': 'Gula Pasir',
              'foto_koperasi': '',
            },
          ),
        ),
      );

      // Beri waktu FutureBuilder (load asset) dan SvgPicture (decode+render).
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Preview Desain'), findsOneWidget);
      expect(find.text('A4 Portrait'), findsOneWidget);

      // UX kanvas: TIDAK ada badge pensil/kamera mengambang lagi.
      expect(find.byIcon(Icons.edit), findsNothing);
      expect(find.byIcon(Icons.camera_alt_outlined), findsNothing);

      // Slot foto kosong tampil sebagai frame di dalam kanvas.
      expect(find.byIcon(Icons.add_photo_alternate_outlined), findsOneWidget);

      // Ketuk frame foto -> muncul aksi in-canvas (Ganti/Crop/Reset),
      // bukan bottom sheet / badge kamera.
      await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Ganti'), findsOneWidget);
      expect(find.text('Crop'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
    },
  );
}
