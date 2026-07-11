import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../databasetag/services/database_tag_repository.dart';
import '../models/asset_design_template.dart';
import '../models/template_field_def.dart';
import '../models/template_form_section.dart';
import '../utils/image_data_uri.dart';
import '../utils/template_accent.dart';
import '../widgets/export_button.dart';
import '../widgets/tag_aware_form_controller.dart';
import '../widgets/tag_aware_form_field.dart';
import 'crop_photo_page.dart';
import 'template_svg_preview_page.dart';

/// Form auto-fill untuk template berbasis SVG/JSON.
///
/// Field yang `tag`-nya (kode_tag) dikenali `DatabaseTagRepository` otomatis
/// terisi/jadi dropdown/derived (lihat `TagAwareFormController`); field yang
/// tidak dikenali tetap kosong untuk diisi manual. Field bertipe `image`
/// tampil sebagai tombol upload foto.
class AssetTemplateFormPage extends StatefulWidget {
  final AssetDesignTemplate template;

  const AssetTemplateFormPage({super.key, required this.template});

  @override
  State<AssetTemplateFormPage> createState() => _AssetTemplateFormPageState();
}

class _AssetTemplateFormPageState extends State<AssetTemplateFormPage> {
  Color get _accent => getTemplateAccent(widget.template);

  final ImageDataUriPicker _imagePicker = const ImageDataUriPicker();

  bool _loading = true;
  late final TagAwareFormController _formController;
  final Map<String, String> _imageValues = {};

  @override
  void initState() {
    super.initState();
    _loadInitialValues();
  }

  Future<void> _loadInitialValues() async {
    final repo = DatabaseTagRepository.instance;
    await repo.ensureLoaded();

    _formController = TagAwareFormController(repo);
    for (final field in widget.template.fields) {
      if (field.type == 'image') {
        _imageValues[field.key] = '';
        continue;
      }
      _formController.registerField(
        formKey: field.key,
        label: field.label,
        kodeTag: field.tag,
      );
    }
    _formController.resolveInitialValues();

    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _formController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(String fieldKey) async {
    final dataUri = await _imagePicker.pickAsDataUri();
    if (dataUri != null) {
      setState(() => _imageValues[fieldKey] = dataUri);
    }
  }

  Future<void> _cropPhoto(String fieldKey) async {
    final bytes = ImageDataUriPicker.decode(_imageValues[fieldKey]);
    if (bytes == null) return;

    final cropped = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => CropPhotoPage(imageBytes: bytes)),
    );
    if (cropped != null) {
      setState(
        () => _imageValues[fieldKey] = ImageDataUriPicker.bytesToDataUri(
          cropped,
        ),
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
        builder: (_) => TemplateSvgPreviewPage(
          template: widget.template,
          initialValues: _collectValues(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                          'Data yang tersedia otomatis terisi dari Bank '
                          'Data. Lengkapi bagian yang masih kosong.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                ..._buildSections(),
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

  List<Widget> _buildSections() {
    final sections = widget.template.formSections.isNotEmpty
        ? widget.template.formSections
        : [
            TemplateFormSection(
              title: 'Data Template',
              fieldKeys: widget.template.fields.map((f) => f.key).toList(),
            ),
          ];

    final fieldsByKey = {for (final f in widget.template.fields) f.key: f};

    return [
      for (final section in sections) ...[
        Text(
          section.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        for (final key in section.fieldKeys)
          if (fieldsByKey[key] != null) _buildField(fieldsByKey[key]!),
        const SizedBox(height: 8),
      ],
    ];
  }

  Widget _buildField(TemplateFieldDef field) {
    if (field.type == 'image') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _photoUploadCard(field),
      );
    }

    return TagAwareFormField(
      controller: _formController,
      formKey: field.key,
      accent: _accent,
    );
  }

  Widget _photoUploadCard(TemplateFieldDef field) {
    final dataUri = _imageValues[field.key] ?? '';
    final bytes = ImageDataUriPicker.decode(dataUri);

    return Container(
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
              onTap: () => _pickPhoto(field.key),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 32, color: _accent),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih ${field.label}',
                    style: const TextStyle(fontSize: 13),
                  ),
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
                        onTap: () => _cropPhoto(field.key),
                      ),
                      const SizedBox(width: 6),
                      _photoActionChip(
                        icon: Icons.edit,
                        label: 'Ganti',
                        onTap: () => _pickPhoto(field.key),
                      ),
                    ],
                  ),
                ),
              ],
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
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
