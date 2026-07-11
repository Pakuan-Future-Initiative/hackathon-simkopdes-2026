import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:template_simkopdes/features/studio_simkopdes/data/sqlite_design_repository.dart';
import 'package:template_simkopdes/features/studio_simkopdes/models/saved_design.dart';
import 'package:template_simkopdes/features/studio_simkopdes/services/local/studio_design_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // sqflite butuh platform channel; pakai FFI in-process untuk unit test.
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  const repo = SqliteDesignRepository();

  setUp(() async {
    final db = await StudioDesignDatabase.instance.database;
    await db.delete('designs');
  });

  SavedDesign design(String id, String category) => SavedDesign(
        designId: id,
        name: 'Template $id',
        category: category,
        presetId: category,
        outputWidth: 1080,
        outputHeight: 1080,
        svgContent: '<svg/>',
        textTags: const [
          DesignPlaceholderTag(key: 'nama_koperasi', label: 'Nama Koperasi'),
        ],
        imageTags: const [
          DesignPlaceholderTag(key: 'logo_koperasi', label: 'Logo Koperasi'),
        ],
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

  test('insert lalu query by category, id, dan round-trip tag', () async {
    await repo.saveDesign(design('d1', 'poster'));
    await repo.saveDesign(design('d2', 'sertifikat'));

    final poster = await repo.getDesignsByCategory('poster');
    expect(poster, hasLength(1));
    expect(poster.first.designId, 'd1');
    // Tag placeholder ter-serialisasi & ter-parse kembali.
    expect(poster.first.textTags.map((t) => t.key), ['nama_koperasi']);
    expect(poster.first.imageTags.map((t) => t.key), ['logo_koperasi']);

    final byId = await repo.getDesignById('d2');
    expect(byId, isNotNull);
    expect(byId!.category, 'sertifikat');

    expect(await repo.getAllDesigns(), hasLength(2));
  });

  test('delete menghapus baris', () async {
    await repo.saveDesign(design('d1', 'poster'));
    await repo.deleteDesign('d1');
    expect(await repo.getAllDesigns(), isEmpty);
  });
}
