/// Data profil koperasi yang ditampilkan di halaman Profil.
///
/// Field-nya persis mengikuti tag `single` yang tersedia di
/// `assets/data/databasetag.json` — lihat `DatabaseTagRepository`.
class KoperasiAccountProfile {
  final String namaKoperasi;
  final String nikKoperasi;
  final String desa;
  final String kecamatan;
  final String manajerKoperasi;
  final String jumlahAnggota;

  const KoperasiAccountProfile({
    required this.namaKoperasi,
    required this.nikKoperasi,
    required this.desa,
    required this.kecamatan,
    required this.manajerKoperasi,
    required this.jumlahAnggota,
  });
}
