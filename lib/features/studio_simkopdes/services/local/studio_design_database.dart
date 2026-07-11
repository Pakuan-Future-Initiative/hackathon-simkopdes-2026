import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Database SQLite lokal untuk desain hasil Custom Template Builder.
///
/// Tabel `designs` menyimpan hasil simpan (SVG + tag placeholder) agar muncul
/// di katalog sesuai kategori. Dibuat terpisah dari cache Bank Data supaya
/// versi/migrasinya independen.
class StudioDesignDatabase {
  StudioDesignDatabase._();

  static final StudioDesignDatabase instance = StudioDesignDatabase._();

  static const String _dbName = 'studio_designs.db';
  static const int _dbVersion = 2;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // v1 menyimpan isi SVG langsung di kolom `svg_content` (TEXT) —
          // desain dengan background foto/shape custom besar bisa membuat
          // baris melebihi batas CursorWindow Android, PERSIS kolom yang
          // sekarang diganti. Baris lama yang sudah kena masalah ini tidak
          // bisa dibaca ulang dengan aman untuk dimigrasikan (justru itu
          // penyebab errornya), jadi tabel dibuat ulang dari nol — desain
          // yang sudah tersimpan sebelum update ini perlu disimpan ulang
          // lewat builder (lihat DesignSvgFileStore untuk skema baru).
          await db.execute('DROP TABLE IF EXISTS designs');
          await _createSchema(db);
        }
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE designs (
        design_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        preset_id TEXT NOT NULL,
        output_width INTEGER NOT NULL,
        output_height INTEGER NOT NULL,
        svg_path TEXT NOT NULL,
        text_tags TEXT NOT NULL,
        image_tags TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_designs_category ON designs (category)',
    );
  }
}
