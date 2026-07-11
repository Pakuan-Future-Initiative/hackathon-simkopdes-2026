import 'package:sqflite/sqflite.dart';

import '../models/saved_design.dart';
import '../services/local/design_svg_file_store.dart';
import '../services/local/studio_design_database.dart';
import 'design_repository.dart';

/// Implementasi [DesignRepository] berbasis SQLite (persisten).
///
/// Isi SVG desain (bisa besar — background foto/shape custom) disimpan di
/// file lokal lewat [DesignSvgFileStore], BUKAN langsung di kolom SQLite —
/// lihat dokumentasi [DesignSvgFileStore] untuk alasannya (CursorWindow
/// overflow di Android). Tabel `designs` hanya menyimpan path filenya.
class SqliteDesignRepository implements DesignRepository {
  const SqliteDesignRepository();

  @override
  Future<void> saveDesign(SavedDesign design) async {
    final db = await StudioDesignDatabase.instance.database;
    final svgPath = await DesignSvgFileStore.instance.write(
      design.designId,
      design.svgContent,
    );
    final row = design.toMap()..['svg_path'] = svgPath;
    await db.insert(
      'designs',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<SavedDesign>> getAllDesigns() async {
    final db = await StudioDesignDatabase.instance.database;
    final rows = await db.query('designs', orderBy: 'created_at DESC');
    return Future.wait(rows.map(_fromRow));
  }

  @override
  Future<List<SavedDesign>> getDesignsByCategory(String category) async {
    final db = await StudioDesignDatabase.instance.database;
    final rows = await db.query(
      'designs',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'created_at DESC',
    );
    return Future.wait(rows.map(_fromRow));
  }

  @override
  Future<SavedDesign?> getDesignById(String designId) async {
    final db = await StudioDesignDatabase.instance.database;
    final rows = await db.query(
      'designs',
      where: 'design_id = ?',
      whereArgs: [designId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  @override
  Future<void> deleteDesign(String designId) async {
    final db = await StudioDesignDatabase.instance.database;
    final rows = await db.query(
      'designs',
      columns: ['svg_path'],
      where: 'design_id = ?',
      whereArgs: [designId],
      limit: 1,
    );
    await db.delete('designs', where: 'design_id = ?', whereArgs: [designId]);
    if (rows.isNotEmpty) {
      await DesignSvgFileStore.instance.delete(rows.first['svg_path'] as String);
    }
  }

  Future<SavedDesign> _fromRow(Map<String, dynamic> row) async {
    final svgContent =
        await DesignSvgFileStore.instance.read(row['svg_path'] as String);
    return SavedDesign.fromMap(row, svgContent: svgContent);
  }
}
