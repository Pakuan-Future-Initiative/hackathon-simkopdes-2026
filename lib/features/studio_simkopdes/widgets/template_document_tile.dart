import 'package:flutter/material.dart';

import '../models/design_template.dart';
import '../utils/template_accent.dart';

/// Tile list sederhana untuk template berbasis dokumen (mis. kategori Surat).
///
/// Sengaja tanpa thumbnail/preview gambar — format aslinya dokumen, bukan
/// desain visual, jadi cukup ikon dokumen + nama + subtitle ukuran.
class TemplateDocumentTile extends StatelessWidget {
  final DesignTemplate template;
  final VoidCallback onTap;

  const TemplateDocumentTile({
    super.key,
    required this.template,
    required this.onTap,
  });

  /// Ringkas ukuran output, mis. "A4 (210 x 297 mm)" -> "A4".
  String get _shortSize {
    final size = template.outputSize;
    final idx = size.indexOf(' (');
    return idx == -1 ? size : size.substring(0, idx);
  }

  @override
  Widget build(BuildContext context) {
    final color = getMockTemplateAccent(template);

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
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      template.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Dokumen • $_shortSize',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
