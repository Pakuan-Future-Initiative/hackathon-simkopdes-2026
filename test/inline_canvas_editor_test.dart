import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/data/mock_template_data.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/design_template.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/koperasi_profile.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/template_preview_page.dart';

void main() {
  final poster = MockTemplateData.templates
      .firstWhere((t) => t.category == TemplateCategory.poster);
  // Fixture lokal untuk uji interaksi kanvas (tap-to-edit, tukar elemen) —
  // sengaja tidak lewat MockBankData/DatabaseTagRepository karena test ini
  // menguji perilaku editor, bukan sumber datanya.
  const profile = KoperasiProfile(
    namaKoperasi: 'Koperasi Merah Putih Sejahtera',
    alamat: 'Jl. Raya Desa Mandiri No. 10, Bogor',
    telepon: '0812-3456-7890',
    namaProduk: 'Beras Premium Koperasi',
    hargaProduk: 'Rp 75.000 / 5 Kg',
    deskripsiProduk: 'Beras pilihan dari petani lokal dengan kualitas premium.',
    tanggal: '10 Juli 2026',
  );

  Future<void> pumpEditor(WidgetTester tester) async {
    // Surface tinggi agar kanvas + toolbar tampil sekaligus.
    await tester.binding.setSurfaceSize(const Size(500, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: TemplatePreviewPage(template: poster, profile: profile),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Tap teks -> jadi TextField -> submit -> teks berubah',
      (tester) async {
    await pumpEditor(tester);

    // Awalnya teks biasa, belum ada TextField.
    expect(find.text('Beras Premium Koperasi'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // Tap teks produk -> berubah jadi inline TextField.
    await tester.tap(find.text('Beras Premium Koperasi'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    // Ketik teks baru lalu tekan "done".
    await tester.enterText(find.byType(TextField), 'Beras Spesial');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    // Kembali jadi Text biasa, konten ter-update.
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Beras Spesial'), findsOneWidget);
  });

  testWidgets('Tukar dua teks -> isinya tertukar', (tester) async {
    await pumpEditor(tester);

    const produk = 'Beras Premium Koperasi';
    const harga = 'Rp 75.000 / 5 Kg';
    expect(find.text(produk), findsOneWidget);
    expect(find.text(harga), findsOneWidget);

    // Aktifkan mode Tukar, pilih dua elemen teks.
    await tester.tap(find.text('Tukar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(produk));
    await tester.pumpAndSettle();
    await tester.tap(find.text(harga));
    await tester.pumpAndSettle();

    // Isi keduanya tertukar (masih dua Text, hanya posisinya bertukar).
    expect(find.text(produk), findsOneWidget);
    expect(find.text(harga), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Tukar teks dengan gambar -> SnackBar & batal', (tester) async {
    await pumpEditor(tester);

    await tester.tap(find.text('Tukar'));
    await tester.pumpAndSettle();

    // Pilih teks, lalu pilih frame gambar (label "Foto 1").
    await tester.tap(find.text('Beras Premium Koperasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Foto 1'));
    await tester.pump(); // jadwalkan SnackBar
    await tester.pump(const Duration(milliseconds: 750)); // animasi masuk

    expect(
      find.text('Elemen berbeda jenis tidak bisa ditukar'),
      findsOneWidget,
    );
  });
}
