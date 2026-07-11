import '../databasetag/services/database_tag_repository.dart';
import '../models/koperasi_profile.dart';

/// "Bank Data SIMKOPDES" untuk kategori Surat (`TemplateFormPage`).
///
/// Field yang kode_tag-nya ada di `assets/data/databasetag.json` otomatis
/// terisi; field lain (alamat, produk, dst — belum ada di skema pusat)
/// dikosongkan agar tetap bisa diisi manual, sama seperti pola auto-fill di
/// alur form lainnya.
class MockBankData {
  const MockBankData();

  Future<KoperasiProfile> fetchProfile() async {
    final repo = DatabaseTagRepository.instance;
    await repo.ensureLoaded();
    return KoperasiProfile(
      namaKoperasi: repo.singleValue('ik_nama_koperasi') ?? '',
      alamat: '',
      telepon: '',
      namaProduk: '',
      hargaProduk: '',
      deskripsiProduk: '',
      tanggal: '',
    );
  }
}
