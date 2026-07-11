import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/design_repository.dart';
import '../models/design_template.dart' show TemplateCategory;
import '../models/saved_design.dart';
import '../utils/template_accent.dart';
import 'saved_design_form_page.dart';

/// Detail desain buatan sendiri: preview SVG + daftar tag placeholder.
///
/// Diperlakukan sama seperti template katalog bawaan: tombol "Gunakan
/// Template" membuka form isi data lalu preview/generate/export
/// ([SavedDesignFormPage] -> [SavedDesignPreviewPage]), memakai tag
/// placeholder (+ posisinya) yang tersimpan dari Custom Template Builder.
class SavedDesignDetailPage extends StatelessWidget {
  final SavedDesign design;

  const SavedDesignDetailPage({super.key, required this.design});

  TemplateCategory? get _category {
    for (final c in TemplateCategory.values) {
      if (c.name == design.category) return c;
    }
    return null;
  }

  Color get _accent => accentForCategoryKey(design.category);

  void _useTemplate(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SavedDesignFormPage(design: design),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus desain?'),
        content: Text('"${design.name}" akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await DesignRepositoryHolder.instance.deleteDesign(design.designId);
    if (context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Desain',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: _accent.withValues(alpha: 0.06),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: AspectRatio(
              aspectRatio: design.outputWidth / design.outputHeight,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SvgPicture.string(design.svgContent, fit: BoxFit.contain),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            design.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _chip(_category?.label ?? design.category, _accent),
              _chip('${design.outputWidth}×${design.outputHeight}',
                  Colors.grey.shade700),
            ],
          ),
          const SizedBox(height: 20),
          _tagSection(
            'Tag Teks (${design.textTags.length})',
            design.textTags,
            Icons.text_fields,
          ),
          const SizedBox(height: 16),
          _tagSection(
            'Tag Gambar (${design.imageTags.length})',
            design.imageTags,
            Icons.image_outlined,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: _accent),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Tag placeholder di atas akan dipakai untuk mengisi form '
                    'saat "Gunakan Template".',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _useTemplate(context),
              icon: const Icon(Icons.edit_document),
              label: const Text('Gunakan Template'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tagSection(
    String title,
    List<DesignPlaceholderTag> tags,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (tags.isEmpty)
          Text(
            'Belum ada.',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 14, color: Colors.grey.shade700),
                      const SizedBox(width: 6),
                      Text(
                        tag.key,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
