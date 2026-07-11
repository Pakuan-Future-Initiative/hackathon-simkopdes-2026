import 'package:flutter/material.dart';

import '../models/generated_output.dart';

/// Bottom sheet pemilihan format output (PNG / JPG / PDF).
///
/// Mengembalikan [OutputFormat] yang dipilih, atau `null` jika dibatalkan.
class OutputFormatSheet extends StatelessWidget {
  final Color accentColor;

  const OutputFormatSheet({super.key, required this.accentColor});

  static Future<OutputFormat?> show(
    BuildContext context, {
    required Color accentColor,
  }) {
    return showModalBottomSheet<OutputFormat>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => OutputFormatSheet(accentColor: accentColor),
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
              'Pilih Format Export',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'File akan disimpan lokal di perangkat Anda.',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            _tile(
              context,
              OutputFormat.png,
              Icons.image_outlined,
              'Gambar transparan berkualitas tinggi.',
            ),
            _tile(
              context,
              OutputFormat.jpg,
              Icons.photo_outlined,
              'Ukuran file lebih kecil, cocok untuk dibagikan.',
            ),
            _tile(
              context,
              OutputFormat.pdf,
              Icons.picture_as_pdf_outlined,
              'Dokumen siap cetak (khususnya surat & sertifikat).',
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    OutputFormat format,
    IconData icon,
    String subtitle,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: accentColor.withValues(alpha: 0.12),
        child: Icon(icon, color: accentColor),
      ),
      title: Text(
        'Export ${format.label}',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).pop(format),
    );
  }
}
