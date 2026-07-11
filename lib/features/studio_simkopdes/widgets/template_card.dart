import 'package:flutter/material.dart';

import '../models/design_template.dart';

/// Kartu grid ala Pinterest untuk satu template di katalog.
///
/// Hanya menampilkan thumbnail (placeholder gradient ringan, belum ada aset
/// gambar asli), nama template, dan kategori/ukuran output.
class TemplateCard extends StatelessWidget {
  final DesignTemplate template;
  final VoidCallback onTap;

  const TemplateCard({
    super.key,
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = template.primaryColor;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: _Thumbnail(template: template, color: color),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${template.category.label} • ${template.outputSize}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder thumbnail ringan berbasis warna template (belum ada aset
/// gambar asli). Cukup gradient + ikon kategori agar grid tidak terasa
/// kosong tanpa perlu memuat gambar besar.
class _Thumbnail extends StatelessWidget {
  final DesignTemplate template;
  final Color color;

  const _Thumbnail({required this.template, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.16),
            color.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Center(
        child: Icon(template.category.icon, color: color, size: 34),
      ),
    );
  }
}
