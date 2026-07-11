/// Profil koperasi + data produk yang berasal dari "Bank Data SIMKOPDES".
///
/// Untuk MVP data ini di-mock secara lokal (lihat `data/mock_bank_data.dart`).
/// Ketika backend SIMKOPDES sudah tersedia, cukup ganti sumber data-nya
/// tanpa mengubah UI karena semua form membaca dari model ini.
class KoperasiProfile {
  final String namaKoperasi;
  final String alamat;
  final String telepon;
  final String namaProduk;
  final String hargaProduk;
  final String deskripsiProduk;
  final String tanggal;

  const KoperasiProfile({
    required this.namaKoperasi,
    required this.alamat,
    required this.telepon,
    required this.namaProduk,
    required this.hargaProduk,
    required this.deskripsiProduk,
    required this.tanggal,
  });

  KoperasiProfile copyWith({
    String? namaKoperasi,
    String? alamat,
    String? telepon,
    String? namaProduk,
    String? hargaProduk,
    String? deskripsiProduk,
    String? tanggal,
  }) {
    return KoperasiProfile(
      namaKoperasi: namaKoperasi ?? this.namaKoperasi,
      alamat: alamat ?? this.alamat,
      telepon: telepon ?? this.telepon,
      namaProduk: namaProduk ?? this.namaProduk,
      hargaProduk: hargaProduk ?? this.hargaProduk,
      deskripsiProduk: deskripsiProduk ?? this.deskripsiProduk,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}
