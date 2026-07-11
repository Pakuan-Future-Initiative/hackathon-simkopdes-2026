import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/main.dart';

void main() {
  testWidgets('Beranda tampil sebagai halaman awal dengan bottom nav', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SimkopdesStudioApp());
    await tester.pumpAndSettle();

    // Beranda adalah halaman awal, dengan pintu masuk ke Studio SIMKOPDES.
    expect(find.textContaining('Studio'), findsWidgets);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });

  testWidgets('Tab Studio membuka halaman Studio SIMKOPDES yang sudah ada', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SimkopdesStudioApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Studio').first);
    await tester.pumpAndSettle();

    expect(find.text('Pilih Kategori Desain'), findsOneWidget);
  });
}
