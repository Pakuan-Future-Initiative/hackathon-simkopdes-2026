import 'package:flutter/material.dart';

import '../data/mock_template_data.dart';
import '../models/design_template.dart';
import 'create_template_entry_page.dart';
import 'template_catalog_page.dart';

/// Halaman utama Studio SIMKOPDES.
///
/// Menampilkan kategori desain (Poster, Sosial Media, Label, Surat,
/// Sertifikat). Tap kategori -> katalog template kategori tersebut.
class StudioHomePage extends StatelessWidget {
  const StudioHomePage({super.key});

  static const Color kPrimary = Color(0xFF095666);

  // Konfigurasi grid (dipakai untuk menghitung tinggi card yang compact).
  static const double _gridSpacing = 10;
  static const double _pagePadding = 16;
  static const double _cardHeight = 108; // target 100–115 px

  @override
  Widget build(BuildContext context) {
    final categories = MockTemplateData.categories;

    // Hitung aspect ratio agar tinggi card ~108 px pada 2 kolom, apa pun
    // lebar layarnya.
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth =
        (screenWidth - (_pagePadding * 2) - _gridSpacing) / 2;
    final childAspectRatio = cardWidth / _cardHeight;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text.rich(
          const TextSpan(
            children: [
              TextSpan(
                text: 'Karya',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              TextSpan(
                text: ' by Simkopdes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(_pagePadding),
        children: [
          const Text(
            'Pilih Kategori Desain',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Buat aset desain siap pakai dari template resmi Kemenkop.',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: _gridSpacing,
            crossAxisSpacing: _gridSpacing,
            childAspectRatio: childAspectRatio,
            children: categories
                .map((c) => _categoryTile(context, c))
                .toList(),
          ),
          const SizedBox(height: 16),
          _buatTemplateBaruCard(context),
          // Ruang kosong untuk elemen tutorial nanti.
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  /// Menu masuk ke builder template kustom.
  Widget _buatTemplateBaruCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const CreateTemplateEntryPage(),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: kPrimary,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Buat Template Baru',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Rancang template sendiri dari Canvas Kosong atau '
                    'Upload Background.',
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _categoryTile(BuildContext context, TemplateCategory category) {
    final count = MockTemplateData.byCategory(category).length;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TemplateCatalogPage(category: category),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(category.icon, color: kPrimary, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count template',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
