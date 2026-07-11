import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_simkopdes/features/studio_simkopdes/data/design_repository.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/design_template.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/saved_design.dart';
import 'package:template_simkopdes/features/studio_simkopdes/pages/template_catalog_page.dart';

void main() {
  tearDown(DesignRepositoryHolder.reset);

  const svg =
      '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100">'
      '<rect width="100" height="100" fill="#095666"/></svg>';

  testWidgets('Desain buatan sendiri muncul di katalog kategori Poster',
      (tester) async {
    final repo = InMemoryDesignRepository();
    await repo.saveDesign(
      SavedDesign(
        designId: 'd1',
        name: 'Poster Buatanku',
        category: 'poster',
        presetId: 'poster',
        outputWidth: 2480,
        outputHeight: 3508,
        svgContent: svg,
        createdAt: 1,
      ),
    );
    DesignRepositoryHolder.instance = repo;

    await tester.pumpWidget(
      const MaterialApp(
        home: TemplateCatalogPage(category: TemplateCategory.poster),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Poster Buatanku'), findsOneWidget);
    expect(find.text('Buatanmu'), findsWidgets);
  });

  testWidgets('Desain kategori lain tidak muncul di katalog Poster',
      (tester) async {
    final repo = InMemoryDesignRepository();
    await repo.saveDesign(
      SavedDesign(
        designId: 'd2',
        name: 'Sertifikat Buatanku',
        category: 'sertifikat',
        presetId: 'sertifikat',
        outputWidth: 3508,
        outputHeight: 2480,
        svgContent: svg,
        createdAt: 1,
      ),
    );
    DesignRepositoryHolder.instance = repo;

    await tester.pumpWidget(
      const MaterialApp(
        home: TemplateCatalogPage(category: TemplateCategory.poster),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Sertifikat Buatanku'), findsNothing);
  });
}
