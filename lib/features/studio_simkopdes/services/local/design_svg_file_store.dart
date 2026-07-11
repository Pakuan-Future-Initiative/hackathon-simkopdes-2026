import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Penyimpanan isi SVG desain sebagai file lokal, terpisah dari tabel
/// `designs` di SQLite.
///
/// Desain dengan background foto atau shape custom (SVG dari
/// `assets/shapes/`) bisa menghasilkan string SVG berukuran beberapa MB.
/// Kalau disimpan langsung di kolom TEXT, satu baris tabel bisa melebihi
/// batas `CursorWindow` Android (~2MB) sehingga QUERY untuk kategori itu
/// gagal total ("Row too big to fit into CursorWindow") — desain jadi tidak
/// muncul sama sekali di katalog, walau desain lain (yang SVG-nya kecil,
/// mis. sertifikat tanpa foto) tetap tampil normal. Menyimpan isi SVG di
/// file (bukan lewat Cursor) menghilangkan batas ukuran ini sama sekali.
class DesignSvgFileStore {
  const DesignSvgFileStore._();

  static const DesignSvgFileStore instance = DesignSvgFileStore._();

  Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'studio_designs'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> write(String designId, String svgContent) async {
    final dir = await _dir();
    final file = File(p.join(dir.path, '$designId.svg'));
    await file.writeAsString(svgContent);
    return file.path;
  }

  Future<String> read(String path) => File(path).readAsString();

  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
