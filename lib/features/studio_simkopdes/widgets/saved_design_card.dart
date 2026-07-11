import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/design_template.dart' show TemplateCategory;
import '../models/saved_design.dart';

/// Kartu katalog untuk desain buatan sendiri (hasil Custom Template Builder).
///
/// Thumbnail dirender langsung dari [SavedDesign.svgContent] (SVG string),
/// dengan badge kecil penanda "Buatanmu".
class SavedDesignCard extends StatelessWidget {
  final SavedDesign design;
  final VoidCallback onTap;

  const SavedDesignCard({
    super.key,
    required this.design,
    required this.onTap,
  });

  String get _categoryLabel {
    for (final c in TemplateCategory.values) {
      if (c.name == design.category) return c.label;
    }
    return design.category;
  }

  @override
  Widget build(BuildContext context) {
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
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: Colors.white),
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: SvgPicture.string(
                        design.svgContent,
                        fit: BoxFit.contain,
                        placeholderBuilder: (_) => const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Buatanmu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      design.name,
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
                      '$_categoryLabel • ${design.outputWidth}×${design.outputHeight}',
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
