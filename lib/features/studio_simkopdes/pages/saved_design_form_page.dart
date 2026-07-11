import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../databasetag/services/database_tag_repository.dart';
import '../models/saved_design.dart';
import '../utils/image_data_uri.dart';
import '../utils/template_accent.dart';
import '../widgets/export_button.dart';
import '../widgets/tag_aware_form_controller.dart';
import '../widgets/tag_aware_form_field.dart';
import 'crop_photo_page.dart';
import 'saved_design_preview_page.dart';

/// Form isi data untuk desain hasil Custom Template Builder ("Gunakan
/// Template" pada [SavedDesignDetailPage]).
///
/// Field diambil dari tag placeholder yang tersimpan di [SavedDesign] (bukan
/// dari definisi template tetap seperti template SVG bawaan). `tag.key`
/// dipakai langsung sebagai kode_tag: kalau cocok dengan
/// `DatabaseTagRepository` otomatis terisi/jadi dropdown/derived (lihat
/// `TagAwareFormController`); kalau tidak (mis. elemen belum dipetakan ke
/// metadata apapun) tetap kosong untuk diisi manual — pola yang sama dengan
/// [AssetTemplateFormPage].
class SavedDesignFormPage extends StatefulWidget {
  final SavedDesign design;

  const SavedDesignFormPage({super.key, required this.design});

  @override
  State<SavedDesignFormPage> createState() => _SavedDesignFormPageState();
}

class _SavedDesignFormPageState extends State<SavedDesignFormPage> {
  final ImageDataUriPicker _imagePicker = const ImageDataUriPicker();
  bool _loading = true;
  late final TagAwareFormController _formController;
  final Map<String, String> _imageValues = {};

  Color get _accent => accentForCategoryKey(widget.design.category);

  @override
  void initState() {
    super.initState();
    _loadInitialValues();
  }

  Future<void> _loadInitialValues() async {
    final repo = DatabaseTagRepository.instance;
    await repo.ensureLoaded();

    _formController = TagAwareFormController(repo);
    for (final tag in widget.design.textTags) {
      _formController.registerField(
        formKey: tag.key,
        label: tag.label,
        kodeTag: tag.key,
      );
    }
    _formController.resolveInitialValues();

    for (final tag in widget.design.imageTags) {
      _imageValues[tag.key] = '';
    }

    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _formController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(String key) async {
    final dataUri = await _imagePicker.pickAsDataUri();
    if (dataUri != null) setState(() => _imageValues[key] = dataUri);
  }

  Future<void> _cropPhoto(String key) async {
    final bytes = ImageDataUriPicker.decode(_imageValues[key]);
    if (bytes == null) return;
    final cropped = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => CropPhotoPage(imageBytes: bytes)),
    );
    if (cropped != null) {
      setState(
        () => _imageValues[key] = ImageDataUriPicker.bytesToDataUri(cropped),
      );
    }
  }

  Map<String, String> _collectValues() {
    final values = _formController.collectValues();
    values.addAll(_imageValues);
    return values;
  }

  void _goToPreview() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SavedDesignPreviewPage(
          design: widget.design,
          initialValues: _collectValues(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFields =
        widget.design.textTags.isNotEmpty || widget.design.imageTags.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Lengkapi Data',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: _accent, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Data yang tersedia otomatis terisi dari Database Tag. '
                    'Lengkapi bagian yang masih kosong.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          if (!hasFields)
            Text(
              'Template ini belum punya placeholder teks/gambar. Anda bisa '
              'langsung lanjut ke preview.',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
            ),
          if (widget.design.textTags.isNotEmpty) ...[
            const Text(
              'Teks',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final tag in widget.design.textTags)
              TagAwareFormField(
                controller: _formController,
                formKey: tag.key,
                accent: _accent,
              ),
            const SizedBox(height: 8),
          ],
          if (widget.design.imageTags.isNotEmpty) ...[
            const Text(
              'Gambar',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final tag in widget.design.imageTags) _photoUploadCard(tag),
          ],
        ],
      ),
      bottomNavigationBar: _loading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ExportButton(
                  icon: Icons.visibility_outlined,
                  label: 'Lanjut ke Preview',
                  color: _accent,
                  onPressed: _goToPreview,
                ),
              ),
            ),
    );
  }

  Widget _photoUploadCard(DesignPlaceholderTag tag) {
    final dataUri = _imageValues[tag.key] ?? '';
    final bytes = ImageDataUriPicker.decode(dataUri);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: bytes == null ? Colors.grey.shade300 : _accent,
            width: bytes == null ? 1 : 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: bytes == null
            ? InkWell(
                onTap: () => _pickPhoto(tag.key),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 32, color: _accent),
                    const SizedBox(height: 8),
                    Text('Pilih ${tag.label}', style: const TextStyle(fontSize: 13)),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(bytes, fit: BoxFit.cover),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _photoActionChip(
                          icon: Icons.crop,
                          label: 'Crop',
                          onTap: () => _cropPhoto(tag.key),
                        ),
                        const SizedBox(width: 6),
                        _photoActionChip(
                          icon: Icons.edit,
                          label: 'Ganti',
                          onTap: () => _pickPhoto(tag.key),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _photoActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
