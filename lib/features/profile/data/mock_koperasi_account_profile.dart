import '../../studio_simkopdes/databasetag/services/database_tag_repository.dart';
import '../models/koperasi_account_profile.dart';

/// Memuat [KoperasiAccountProfile] dari sumber data terpusat
/// `assets/data/databasetag.json` (lewat [DatabaseTagRepository]).
class KoperasiAccountProfileLoader {
  const KoperasiAccountProfileLoader();

  Future<KoperasiAccountProfile> load() async {
    final repo = DatabaseTagRepository.instance;
    await repo.ensureLoaded();

    return KoperasiAccountProfile(
      namaKoperasi: repo.singleValue('ik_nama_koperasi') ?? '',
      nikKoperasi: repo.singleValue('ik_nik_koperasi') ?? '',
      desa: repo.singleValue('ik_desa') ?? '',
      kecamatan: repo.singleValue('ik_kecamatan') ?? '',
      manajerKoperasi: repo.singleValue('ik_manajer_koperasi') ?? '',
      jumlahAnggota: repo.singleValue('ik_jumlah_anggota') ?? '',
    );
  }
}
