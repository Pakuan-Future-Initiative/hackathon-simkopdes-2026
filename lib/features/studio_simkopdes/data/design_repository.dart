import '../models/saved_design.dart';

/// Kontrak akses tabel `designs` (desain hasil builder).
abstract class DesignRepository {
  Future<void> saveDesign(SavedDesign design);

  /// Semua desain, terbaru dulu.
  Future<List<SavedDesign>> getAllDesigns();

  /// Desain untuk satu kategori katalog (nilai `TemplateCategory.name`).
  Future<List<SavedDesign>> getDesignsByCategory(String category);

  Future<SavedDesign?> getDesignById(String designId);

  Future<void> deleteDesign(String designId);
}

/// Implementasi in-memory (untuk test / fallback tanpa DB).
class InMemoryDesignRepository implements DesignRepository {
  final List<SavedDesign> _items = [];

  @override
  Future<void> saveDesign(SavedDesign design) async {
    _items.removeWhere((d) => d.designId == design.designId);
    _items.add(design);
  }

  @override
  Future<List<SavedDesign>> getAllDesigns() async {
    final list = [..._items]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<SavedDesign>> getDesignsByCategory(String category) async {
    final list = _items.where((d) => d.category == category).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<SavedDesign?> getDesignById(String designId) async {
    for (final d in _items) {
      if (d.designId == designId) return d;
    }
    return null;
  }

  @override
  Future<void> deleteDesign(String designId) async {
    _items.removeWhere((d) => d.designId == designId);
  }
}

/// Service-locator sederhana agar builder (tulis) & katalog (baca) memakai
/// repository yang sama. Default SQLite; test bisa menimpanya dengan in-memory.
class DesignRepositoryHolder {
  DesignRepositoryHolder._();

  static DesignRepository? _instance;

  static DesignRepository get instance =>
      _instance ??= _defaultFactory != null
          ? _defaultFactory!()
          : InMemoryDesignRepository();

  static set instance(DesignRepository repo) => _instance = repo;

  /// Factory default (di-set di `main`/bootstrap ke SQLite). Dipisah agar file
  /// ini tidak tergantung langsung ke implementasi SQLite.
  static DesignRepository Function()? _defaultFactory;

  static void registerDefaultFactory(DesignRepository Function() factory) {
    _defaultFactory = factory;
  }

  /// Reset (dipakai test).
  static void reset() => _instance = null;
}
