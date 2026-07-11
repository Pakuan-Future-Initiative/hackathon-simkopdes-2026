import 'package:flutter/material.dart';

import '../data/canvas_preset_data.dart';
import '../models/canvas_preset.dart';
import '../utils/template_accent.dart';
import 'custom_template_builder_page.dart';

/// Titik masuk fitur "Buat Template Baru".
///
/// Langkah 1: pilih mode (Canvas Kosong / Upload Background).
/// Langkah 2: pilih preset kanvas -> masuk builder.
class CreateTemplateEntryPage extends StatefulWidget {
  const CreateTemplateEntryPage({super.key});

  @override
  State<CreateTemplateEntryPage> createState() =>
      _CreateTemplateEntryPageState();
}

class _CreateTemplateEntryPageState extends State<CreateTemplateEntryPage> {
  static const Color _accent = kDefaultAccent;

  BuilderMode? _mode;

  void _openBuilder(CanvasPreset preset) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomTemplateBuilderPage(
          mode: _mode!,
          preset: preset,
        ),
      ),
    );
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
          'Buat Template Baru',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: _mode != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _mode = null),
              )
            : null,
      ),
      body: _mode == null ? _buildModeStep() : _buildPresetStep(),
    );
  }

  // ---------------------------------------------------------------------------
  // Langkah 1: mode
  // ---------------------------------------------------------------------------

  Widget _buildModeStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Pilih Mode',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Mulai dari kanvas kosong, atau unggah background siap pakai '
          '(Canva/Figma) lalu tinggal menaruh placeholder.',
          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 16),
        _modeCard(
          icon: Icons.dashboard_customize_outlined,
          title: 'Canvas Kosong',
          subtitle:
              'Atur warna latar, tambah shape, teks, dan gambar dari nol.',
          onTap: () => setState(() => _mode = BuilderMode.blank),
        ),
        const SizedBox(height: 12),
        _modeCard(
          icon: Icons.wallpaper_outlined,
          title: 'Upload Background',
          subtitle:
              'Pakai desain jadi sebagai latar, cukup tambah placeholder '
              'teks & gambar. Cocok untuk Sertifikat, Poster, Surat.',
          onTap: () => setState(() => _mode = BuilderMode.uploadBackground),
        ),
      ],
    );
  }

  Widget _modeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _accent, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Langkah 2: preset
  // ---------------------------------------------------------------------------

  Widget _buildPresetStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          _mode == BuilderMode.blank
              ? 'Canvas Kosong — Pilih Ukuran Kanvas'
              : 'Upload Background — Pilih Ukuran Kanvas',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final preset in CanvasPresetData.presets) ...[
          _presetTile(preset),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _presetTile(CanvasPreset preset) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openBuilder(preset),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Thumbnail proporsi preset.
            SizedBox(
              width: 52,
              height: 52,
              child: Center(
                child: AspectRatio(
                  aspectRatio: preset.aspectRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.12),
                      border: Border.all(color: _accent, width: 1),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preset.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Output ${preset.outputWidth}×${preset.outputHeight}',
                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
