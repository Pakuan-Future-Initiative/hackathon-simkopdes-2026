import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/saved_design.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/saved_design_detail_page.dart';

void main() {
  // Desain contoh dengan tag + layout, seperti hasil nyata dari
  // Custom Template Builder (lihat DesignSvgBuilder.collectTags).
  final design = SavedDesign(
    designId: 'design_1',
    name: 'Poster Buatanku',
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
        '{{ik_nama_koperasi}}</text>'
        '<rect x="200" y="400" width="600" height="300" fill="#F3F4F6" '
        'stroke="#9CA3AF" stroke-width="2"/>\n'
        '<image x="200" y="400" width="600" height="300" '
        'preserveAspectRatio="xMidYMid slice" xlink:href="{{foto_produk_1}}"/>'
        '</svg>',
    textTags: const [
      DesignPlaceholderTag(
        key: 'ik_nama_koperasi',
        label: 'Nama Koperasi',
        layout: DesignTagLayout(
          x: 500,
          y: 200,
          fontSize: 55,
          anchor: 'middle',
        ),
      ),
    ],
    imageTags: const [
      DesignPlaceholderTag(
        key: 'foto_produk_1',
        label: 'Foto Produk 1',
        layout: DesignTagLayout(x: 200, y: 400, width: 600, height: 300),
      ),
    ],
    createdAt: 1,
  );

  testWidgets(
    'Gunakan Template: detail -> form (auto-fill + manual) -> preview inline-edit',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(home: SavedDesignDetailPage(design: design)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tombol "Gunakan Template" ada, sama seperti template katalog bawaan.
      expect(find.text('Gunakan Template'), findsOneWidget);
      await tester.tap(find.text('Gunakan Template'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Form menampilkan field sesuai tag tersimpan.
      expect(find.text('Lengkapi Data'), findsOneWidget);
      expect(find.text('Nama Koperasi'), findsOneWidget);
      expect(find.text('Pilih Foto Produk 1'), findsOneWidget);

      // ik_nama_koperasi auto-fill dari Database Tag.
      final fieldFinder = find.widgetWithText(TextField, 'Nama Koperasi');
      final fieldWidget = tester.widget<TextField>(fieldFinder);
      expect(fieldWidget.controller!.text, isNotEmpty);

      await tester.tap(find.text('Lanjut ke Preview'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Preview kanvas tampil, dengan info inline-edit (bukan pensil/bottom sheet).
      expect(find.text('Preview Desain'), findsOneWidget);
      expect(
        find.textContaining('Ketuk teks untuk mengedit langsung di kanvas'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.edit), findsNothing);

      // Ketuk area teks -> jadi TextField inline (bukan bottom sheet).
      await tester.tapAt(const Offset(250, 100));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);

      // Export & Share tetap ada.
      expect(find.text('Export'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
    },
  );
}
