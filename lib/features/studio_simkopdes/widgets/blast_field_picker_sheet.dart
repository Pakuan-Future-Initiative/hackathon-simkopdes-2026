import 'package:flutter/material.dart';

import '../databasetag/models/data_tag_field.dart';

/// Satu field/placeholder yang eligible untuk "Blasting" — kode_tag-nya
/// bertipe dropdown (`sumber_data: list`). Dipakai bersama oleh
/// `TemplateSvgPreviewPage` (template SVG bawaan, [formKey] = `key` SVG
/// placeholder) dan `SavedDesignPreviewPage` (desain Custom Template
/// Builder, [formKey] = `key` tag tersimpan).
class BlastFieldOption {
  final String formKey;
  final String fieldLabel;
  final DataTagField tagDef;

  const BlastFieldOption({
    required this.formKey,
    required this.fieldLabel,
    required this.tagDef,
  });
}

/// Bottom sheet langkah 1 Blasting: pilih field dropdown mana yang jadi
/// dasar generate massal (mis. "Anggota" atau "Produk").
class BlastFieldPickerSheet extends StatelessWidget {
  final List<BlastFieldOption> options;
  final Color accentColor;

  const BlastFieldPickerSheet({
    super.key,
    required this.options,
    required this.accentColor,
  });

  static Future<BlastFieldOption?> show(
    BuildContext context, {
    required List<BlastFieldOption> options,
    required Color accentColor,
  }) {
    return showModalBottomSheet<BlastFieldOption>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          BlastFieldPickerSheet(options: options, accentColor: accentColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Blasting Berdasarkan Apa?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih field yang mau di-generate massal untuk banyak value sekaligus.',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            for (final option in options)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: accentColor.withValues(alpha: 0.12),
                  child: Icon(Icons.dynamic_feed_rounded, color: accentColor),
                ),
                title: Text(
                  option.tagDef.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  option.fieldLabel,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        ),
      ),
    );
  }
}
