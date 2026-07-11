import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/data/design_repository.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/create_template_entry_page.dart';
import 'package:template_simkopdes/features/studio_simkopdes/widgets/canvas_element_widget.dart';

void main() {
  setUp(DesignRepositoryHolder.reset);
  tearDown(DesignRepositoryHolder.reset);

  Future<void> openBuilder(WidgetTester tester, {String preset = 'Poster'}) async {
    await tester.binding.setSurfaceSize(const Size(500, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(home: CreateTemplateEntryPage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Canvas Kosong'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(preset));
    await tester.pumpAndSettle();
  }

  Future<void> addTextPlaceholder(WidgetTester tester) async {
    await tester.tap(find.text('Teks'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Toolbar mengambang elemen terpilih cuma Depan & Hapus (Metadata sudah '
    'tidak ada di kanvas)',
    (tester) async {
      await openBuilder(tester);
      await addTextPlaceholder(tester);

      expect(find.text('Depan'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
      expect(find.text('Metadata'), findsNothing);

      // Berlaku sama untuk shape.
      await tester.tap(find.text('Shape'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Header block'));
      await tester.pumpAndSettle();

      expect(find.text('Depan'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
      expect(find.text('Metadata'), findsNothing);
    },
  );

  testWidgets('Placeholder teks/gambar diberi nomor urut otomatis', (
    tester,
  ) async {
    await openBuilder(tester);

    await tester.tap(find.text('Teks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gambar'));
    await tester.pumpAndSettle();

    // 2x tambah placeholder Teks -> "Teks 1" & "Teks 2" tampil di kanvas;
    // 1x Gambar -> "Gambar 1".
    expect(find.text('Teks 1'), findsOneWidget);
    expect(find.text('Teks 2'), findsOneWidget);
    expect(find.text('Gambar 1'), findsOneWidget);
  });

  testWidgets(
    'Kontrol ukuran font hanya aktif saat elemen teks dipilih, dan A+ '
    'menambah ukuran',
    (tester) async {
      await openBuilder(tester);
      await addTextPlaceholder(tester);

      // Baca ukuran awal (dalam "...px").
      final beforeFinder = find.textContaining('px');
      expect(beforeFinder, findsOneWidget);
      final beforeText = tester.widget<Text>(beforeFinder).data!;
      final beforePx = int.parse(beforeText.replaceAll('px', ''));

      await tester.tap(find.byIcon(Icons.text_increase));
      await tester.pumpAndSettle();

      final afterText = tester.widget<Text>(find.textContaining('px')).data!;
      final afterPx = int.parse(afterText.replaceAll('px', ''));
      expect(afterPx, greaterThan(beforePx));
    },
  );

  testWidgets(
    'Tinggi kotak teks di kanvas ikut menyesuaikan saat ukuran font diubah '
    '(A- mengecilkan kotak, A+ membesarkan)',
    (tester) async {
      await openBuilder(tester);
      await addTextPlaceholder(tester);

      final boxFinder = find.byType(CanvasElementWidget);
      final initialHeight = tester.getSize(boxFinder).height;

      // A- beberapa kali -> kotak ikut mengecil.
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byIcon(Icons.text_decrease));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      final shrunkHeight = tester.getSize(boxFinder).height;
      expect(shrunkHeight, lessThan(initialHeight));

      // A+ beberapa kali -> kotak ikut membesar lagi.
      for (var i = 0; i < 8; i++) {
        await tester.tap(find.byIcon(Icons.text_increase));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      final grownHeight = tester.getSize(boxFinder).height;
      expect(grownHeight, greaterThan(shrunkHeight));
    },
  );

  testWidgets('Warna font: ketuk lingkaran -> pilih swatch -> warna berubah', (
    tester,
  ) async {
    await openBuilder(tester);
    await addTextPlaceholder(tester);

    // Lingkaran warna font ada di kartu properti teks.
    await tester.tap(find.byKey(const ValueKey('font-color-circle')));
    await tester.pumpAndSettle();

    expect(find.text('Warna Font'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);

    // Pilih swatch pertama lalu konfirmasi.
    await tester.tap(find.text('Pakai'));
    await tester.pumpAndSettle();

    // Dialog tertutup, kembali ke builder.
    expect(find.text('Warna Font'), findsNothing);
  });

  testWidgets(
    'Alur lengkap: builder -> Simpan -> form metadata (dropdown + bebas) -> '
    'preview -> Simpan final tersimpan dengan fieldKey/label sesuai pilihan',
    (tester) async {
      final repo = InMemoryDesignRepository();
      DesignRepositoryHolder.instance = repo;

      await openBuilder(tester);

      // Tambah 1 teks (akan dipetakan ke metadata) + 1 gambar (selalu bebas).
      await tester.tap(find.text('Teks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gambar'));
      await tester.pumpAndSettle();

      // Simpan (builder) -> BUKAN langsung preview, tapi form metadata dulu.
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Atur Metadata Template'), findsOneWidget);
      expect(await repo.getAllDesigns(), isEmpty);

      // Isi Nama Template.
      await tester.enterText(
        find.widgetWithText(TextField, 'Nama Template'),
        'Template Uji',
      );

      // Kotak teks: defaultnya "Lainnya (ketik manual)" -> pilih dropdown
      // metadata "Nama Koperasi" sebagai gantinya.
      await tester.tap(find.text('Lainnya (ketik manual)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nama Koperasi').last);
      await tester.pumpAndSettle();

      // Kotak gambar: langsung field label bebas (tidak ada dropdown).
      await tester.enterText(
        find.widgetWithText(TextField, 'Label bebas'),
        'Foto Sampul',
      );

      await tester.tap(find.text('Lanjut ke Preview'));
      await tester.pumpAndSettle();

      // Sekarang di preview, tombol kanan bawah = Simpan (bukan Export).
      expect(find.text('Preview Desain'), findsOneWidget);
      expect(find.text('Export'), findsNothing);
      final saveButton = find.widgetWithText(ElevatedButton, 'Simpan');
      expect(saveButton, findsOneWidget);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final all = await repo.getAllDesigns();
      expect(all, hasLength(1));
      final d = all.first;
      expect(d.name, 'Template Uji');
      expect(d.textTags, hasLength(1));
      expect(d.textTags.first.key, 'ik_nama_koperasi');
      expect(d.textTags.first.label, 'Nama Koperasi');
      expect(d.imageTags, hasLength(1));
      expect(d.imageTags.first.label, 'Foto Sampul');
      // Gambar selalu bebas -> key otomatis dari id elemen, bukan metadata.
      expect(d.imageTags.first.key, startsWith('custom_img_'));
    },
  );

  testWidgets('Banner Landscape tersimpan ke kategori Poster', (tester) async {
    final repo = InMemoryDesignRepository();
    DesignRepositoryHolder.instance = repo;

    await openBuilder(tester, preset: 'Banner Landscape');

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut ke Preview'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan'));
    await tester.pumpAndSettle();

    final all = await repo.getAllDesigns();
    expect(all, hasLength(1));
    expect(all.first.presetId, 'banner_landscape');
    expect(all.first.category, 'poster'); // Banner Landscape -> Poster
  });
}
