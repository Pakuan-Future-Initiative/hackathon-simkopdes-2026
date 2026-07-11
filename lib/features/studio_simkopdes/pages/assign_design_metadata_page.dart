import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../databasetag/models/data_tag_field.dart';
import '../databasetag/services/database_tag_repository.dart';
import '../models/canvas_preset.dart';
import '../models/saved_design.dart';
import '../models/template_element.dart';
import '../services/design_svg_builder.dart';
import '../utils/design_category_mapper.dart';
import '../utils/template_accent.dart';
import '../widgets/export_button.dart';
import 'saved_design_preview_page.dart';

/// Sentinel dropdown untuk "tidak ada metadata yang cocok, ketik manual".
const String _kCustomSentinel = '__custom__';

/// Form pengaturan metadata — dijalankan SETELAH tombol Simpan di
/// [CustomTemplateBuilderPage], SEBELUM preview.
///
/// Prinsipnya sama seperti form "Gunakan Template"
/// ([SavedDesignFormPage]) — satu baris per kotak teks/gambar — tapi di sini
/// yang diisi bukan NILAI, melainkan METADATA-nya:
/// - Kotak teks: dropdown pilih metadata (nama_koperasi, harga, dst), atau
///   "Lainnya (ketik manual)" untuk label bebas.
/// - Kotak gambar: langsung ketik label bebas (tidak ada dropdown metadata).
///
/// Nama Template juga diisi di sini (dipindah dari kanvas builder).
class AssignDesignMetadataPage extends StatefulWidget {
  final List<TemplateElement> elements;
  final CanvasPreset preset;
  final Color backgroundColor;
  final Uint8List? backgroundImage;

  const AssignDesignMetadataPage({
    super.key,
    required this.elements,
    required this.preset,
    required this.backgroundColor,
    this.backgroundImage,
  });

  @override
  State<AssignDesignMetadataPage> createState() =>
      _AssignDesignMetadataPageState();
}

class _AssignDesignMetadataPageState extends State<AssignDesignMetadataPage> {
  Color get _accent => accentForCategoryKey(categoryKeyForPresetId(widget.preset.id));

  final TextEditingController _nameController =
      TextEditingController(text: 'Template Kustom');

  /// id elemen -> key metadata terpilih, atau [_kCustomSentinel] (default).
  final Map<String, String> _selection = {};

  /// id elemen -> controller label bebas (teks mode custom, ATAU gambar
  /// selalu). Diisi awal dengan label default kanvas ("Teks 1"/"Gambar 1").
  final Map<String, TextEditingController> _customLabelControllers = {};

  List<TemplateElement> get _textElements => widget.elements
      .where((e) => e.type == TemplateElementType.textPlaceholder)
      .toList();

  List<TemplateElement> get _imageElements => widget.elements
      .where((e) => e.type == TemplateElementType.imagePlaceholder)
      .toList();

  bool _loading = true;
  List<DataTagField> _tagSchema = const [];

  @override
  void initState() {
    super.initState();
    for (final el in _textElements) {
      _selection[el.id] = _kCustomSentinel;
      _customLabelControllers[el.id] =
          TextEditingController(text: el.label ?? 'Teks');
    }
    for (final el in _imageElements) {
      _customLabelControllers[el.id] =
          TextEditingController(text: el.label ?? 'Gambar');
    }
    _loadTagSchema();
  }

  Future<void> _loadTagSchema() async {
    await DatabaseTagRepository.instance.ensureLoaded();
    if (!mounted) return;
    setState(() {
      _tagSchema = DatabaseTagRepository.instance.schema;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final c in _customLabelControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _confirmAndPreview() {
    // Terapkan metadata/label ke elemen (sekali, saat konfirmasi) — tidak
    // ada perubahan tersimpan kalau user hanya kembali (back) dari halaman
    // ini tanpa menekan tombol di bawah.
    for (final el in _textElements) {
      final selected = _selection[el.id] ?? _kCustomSentinel;
      if (selected == _kCustomSentinel) {
        el.fieldKey = null;
        final typed = _customLabelControllers[el.id]!.text.trim();
        el.label = typed.isEmpty ? (el.label ?? 'Teks') : typed;
      } else {
        final field =
            _tagSchema.firstWhere((f) => f.kodeTag == selected);
        el.fieldKey = field.kodeTag;
        el.label = field.label;
      }
    }
    for (final el in _imageElements) {
      el.fieldKey = null;
      final typed = _customLabelControllers[el.id]!.text.trim();
      el.label = typed.isEmpty ? (el.label ?? 'Gambar') : typed;
    }

    final name = _nameController.text.trim().isEmpty
        ? 'Template Kustom'
        : _nameController.text.trim();

    final svg = DesignSvgBuilder.build(
      elements: widget.elements,
      preset: widget.preset,
      backgroundColor: widget.backgroundColor.toARGB32(),
      backgroundImage: widget.backgroundImage,
    );
    final tags = DesignSvgBuilder.collectTags(
      elements: widget.elements,
      preset: widget.preset,
    );

    final now = DateTime.now().millisecondsSinceEpoch;
    final design = SavedDesign(
      designId: 'design_$now',
      name: name,
      category: categoryKeyForPresetId(widget.preset.id),
      presetId: widget.preset.id,
      outputWidth: widget.preset.outputWidth,
      outputHeight: widget.preset.outputHeight,
      svgContent: svg,
      textTags: tags.textTags,
      imageTags: tags.imageTags,
      createdAt: now,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SavedDesignPreviewPage(
          design: design,
          initialValues: const {},
          isNewTemplate: true,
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
          'Atur Metadata Template',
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
                Icon(Icons.link, color: _accent, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Hubungkan tiap kotak teks/gambar ke metadata (biar bisa '
                    'diisi otomatis nanti), atau ketik label bebas kalau '
                    'tidak ada yang cocok.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Template',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          if (_textElements.isNotEmpty) ...[
            const Text(
              'Teks',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final el in _textElements)
              _textElementCard(el, _tagSchema),
            const SizedBox(height: 8),
          ],
          if (_imageElements.isNotEmpty) ...[
            const Text(
              'Gambar',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final el in _imageElements) _imageElementCard(el),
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
                  onPressed: _confirmAndPreview,
                ),
              ),
            ),
    );
  }

  Widget _textElementCard(TemplateElement el, List<DataTagField> tagFields) {
    final selected = _selection[el.id] ?? _kCustomSentinel;
    final isCustom = selected == _kCustomSentinel;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            el.label ?? 'Teks',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: selected,
            decoration: const InputDecoration(
              labelText: 'Metadata',
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
            items: [
              for (final f in tagFields)
                DropdownMenuItem(value: f.kodeTag, child: Text(f.label)),
              const DropdownMenuItem(
                value: _kCustomSentinel,
                child: Text('Lainnya (ketik manual)'),
              ),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() => _selection[el.id] = v);
            },
          ),
          if (isCustom) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _customLabelControllers[el.id],
              decoration: const InputDecoration(
                labelText: 'Label bebas',
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _imageElementCard(TemplateElement el) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            el.label ?? 'Gambar',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _customLabelControllers[el.id],
            decoration: const InputDecoration(
              labelText: 'Label bebas',
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
