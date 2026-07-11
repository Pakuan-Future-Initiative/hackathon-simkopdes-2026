import 'package:flutter/material.dart';

class _ArtikelDummy {
  const _ArtikelDummy(this.title, this.date);

  final String title;
  final String date;
}

const _dummyArtikel = [
  _ArtikelDummy('Tips Meningkatkan Penjualan Produk Koperasi', '2 hari lalu'),
  _ArtikelDummy('Cara Mengelola Simpanan Anggota dengan Baik', '5 hari lalu'),
];

/// Bagian "Artikel Koperasi" pada halaman Beranda. Masih menampilkan data
/// dummy sampai tersedia sumber artikel yang sesungguhnya.
class ArtikelKoperasiSection extends StatelessWidget {
  const ArtikelKoperasiSection({super.key});

  static const Color kPrimary = Color(0xFF095666);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.article_rounded, size: 20, color: kPrimary),
            const SizedBox(width: 8),
            const Text(
              'Artikel Koperasi',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dummyArtikel.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final artikel = _dummyArtikel[index];
              return _ArtikelCard(title: artikel.title, date: artikel.date);
            },
          ),
        ),
      ],
    );
  }
}

class _ArtikelCard extends StatelessWidget {
  const _ArtikelCard({required this.title, required this.date});

  final String title;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: ArtikelKoperasiSection.kPrimary.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.image_rounded,
              color: ArtikelKoperasiSection.kPrimary.withValues(alpha: 0.4),
              size: 28,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  date,
                  style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
