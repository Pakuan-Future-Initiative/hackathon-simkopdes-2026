import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:screenshot/screenshot.dart';

import '../data/canvas_preset_data.dart';
import '../data/design_repository.dart';
import '../databasetag/models/data_tag_field.dart';
import '../databasetag/services/database_tag_repository.dart';
import '../models/generated_output.dart';
import '../models/saved_design.dart';
import '../services/local_export_service.dart';
import '../services/local_share_service.dart';
import '../utils/design_category_mapper.dart';
import '../utils/image_data_uri.dart';
import '../utils/template_accent.dart';
import '../widgets/blast_field_picker_sheet.dart';
import '../widgets/blast_value_picker_sheet.dart';
import '../widgets/output_format_sheet.dart';
import 'bulk_output_success_page.dart';
import 'crop_photo_page.dart';
import 'output_success_page.dart';

/// Preview + editor kanvas untuk desain hasil Custom Template Builder.
///
/// UX-nya identik dengan [TemplateSvgPreviewPage] (template SVG bawaan): teks
/// diedit *inline* langsung di posisinya, foto berupa frame di dalam kanvas
/// (ketuk -> Ganti/Crop/Reset). Tidak ada ikon pensil/kamera mengambang atau
/// bottom sheet per-field — supaya desain "buatan sendiri" diperlakukan sama
/// seperti template katalog bawaan.
///
/// Bedanya dari [TemplateSvgPreviewPage]: SVG sudah tersedia langsung di
/// [SavedDesign.svgContent] (tidak perlu load dari asset bundle), dan posisi
/// overlay memakai [DesignTagLayout] yang dihitung saat builder menyimpan.
///
/// Dua mode pemakaian, dibedakan lewat [isNewTemplate]:
/// - `false` (default) — dipanggil dari "Gunakan Template" (desain sudah ada
///   di tabel `designs`). Tombol kanan bawah = Export (pilih PNG/JPG/PDF).
/// - `true` — dipanggil langsung setelah tombol Simpan di
///   [CustomTemplateBuilderPage], SEBELUM [design] dipersistensi. Halaman ini
///   jadi ajang uji tampilan (isi teks contoh, upload gambar) memakai
///   interaksi yang sama; tombol kanan bawah berubah jadi "Simpan" yang benar-
///   benar mempersist [design] apa adanya (tag `{{...}}` asli, bukan nilai
///   yang baru diketik di sini — supaya template tetap generik/reusable).
class SavedDesignPreviewPage extends StatefulWidget {
  final SavedDesign design;
  final Map<String, String> initialValues;
  final bool isNewTemplate;

  const SavedDesignPreviewPage({
    super.key,
    required this.design,
    required this.initialValues,
    this.isNewTemplate = false,
  });

  @override
  State<SavedDesignPreviewPage> createState() =>
      _SavedDesignPreviewPageState();
}

class _SavedDesignPreviewPageState extends State<SavedDesignPreviewPage> {
  Color get _accent => accentForCategoryKey(widget.design.category);

  final ImageDataUriPicker _imagePicker = const ImageDataUriPicker();
  final ScreenshotController _screenshotController = ScreenshotController();
  final LocalExportService _exportService = const LocalExportService();
  final LocalShareService _shareService = const LocalShareService();

  final TextEditingController _editController = TextEditingController();
  final FocusNode _editFocus = FocusNode();

  late Map<String, String> _values;

  String? _editingKey;
  String? _selectedImageKey;
  bool _busy = false;

  /// Progres bulk export "Blasting" (file ke berapa dari total), null kalau
  /// sedang bukan proses blasting.
  (int, int)? _blastProgress;

  /// Tag teks yang eligible untuk Blasting (kode_tag-nya `sumber_data:
  /// list`), diisi async begitu `DatabaseTagRepository` siap. Hanya relevan
  /// untuk mode "Gunakan Template" (bukan preview sebelum simpan).
  List<BlastFieldOption> _blastOptions = [];

  @override
  void initState() {
    super.initState();
    _values = Map.of(widget.initialValues);
    if (!widget.isNewTemplate) _loadBlastOptions();
  }

  Future<void> _loadBlastOptions() async {
    final repo = DatabaseTagRepository.instance;
    await repo.ensureLoaded();

    final options = <BlastFieldOption>[];
    for (final tag in widget.design.textTags) {
      final tagDef = repo.byKodeTag(tag.key);
      if (tagDef != null && tagDef.sumberData == DataTagSourceKind.list) {
        options.add(
          BlastFieldOption(formKey: tag.key, fieldLabel: tag.label, tagDef: tagDef),
        );
      }
    }
    if (mounted) setState(() => _blastOptions = options);
  }

  @override
  void dispose() {
    _editController.dispose();
    _editFocus.dispose();
    super.dispose();
  }

  bool get _hasEditableFields =>
      widget.design.textTags.isNotEmpty || widget.design.imageTags.isNotEmpty;

  String get _outputSizeLabel {
    final preset = CanvasPresetData.byId(widget.design.presetId);
    return '${preset.name}  •  '
        '${widget.design.outputWidth}×${widget.design.outputHeight}';
  }

  // ---------------------------------------------------------------------------
  // Render SVG (dengan placeholder tersubstitusi). Tag yang sedang diedit
  // dikosongkan agar tidak dobel dengan TextField inline.
  // ---------------------------------------------------------------------------

  String _buildSvg() {
    var svg = widget.design.svgContent;
    for (final tag in widget.design.textTags) {
      final rawValue = _values[tag.key] ?? '';
      final value = tag.key == _editingKey ? '' : rawValue;
      svg = svg.replaceAll('{{${tag.key}}}', _escapeXml(value));
    }
    for (final tag in widget.design.imageTags) {
      final rawValue = _values[tag.key] ?? '';
      final replacement = rawValue.isEmpty
          ? ImageDataUriPicker.emptyPlaceholder
          : rawValue;
      svg = svg.replaceAll('{{${tag.key}}}', replacement);
    }
    return svg;
  }

  String _escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  // ---------------------------------------------------------------------------
  // Interaksi teks (inline)
  // ---------------------------------------------------------------------------

  void _startTextEdit(String key) {
    setState(() {
      _selectedImageKey = null;
      _editingKey = key;
      _editController.text = _values[key] ?? '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _editFocus.requestFocus();
      _editController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _editController.text.length,
      );
    });
  }

  void _onTextChanged(String key, String value) {
    _values[key] = value;
  }

  void _finishInteraction() {
    if (_editingKey == null && _selectedImageKey == null) return;
    setState(() {
      _editingKey = null;
      _selectedImageKey = null;
    });
    _editFocus.unfocus();
  }

  // ---------------------------------------------------------------------------
  // Interaksi gambar (frame di dalam kanvas)
  // ---------------------------------------------------------------------------

  void _selectImage(String key) {
    setState(() {
      _editingKey = null;
      _selectedImageKey = key;
    });
    _editFocus.unfocus();
  }

  Future<void> _changePhoto(String key) async {
    final dataUri = await _imagePicker.pickAsDataUri();
    if (dataUri != null) {
      setState(() => _values[key] = dataUri);
    }
  }

  Future<void> _cropPhoto(String key) async {
    final bytes = ImageDataUriPicker.decode(_values[key]);
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih foto terlebih dahulu sebelum mengatur crop.'),
        ),
      );
      return;
    }
    final cropped = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => CropPhotoPage(imageBytes: bytes)),
    );
    if (cropped != null) {
      setState(() => _values[key] = ImageDataUriPicker.bytesToDataUri(cropped));
    }
  }

  void _resetPhoto(String key) {
    setState(() => _values[key] = '');
  }

  // ---------------------------------------------------------------------------
  // Overlay elemen editable (teks & gambar) di atas SVG.
  // ---------------------------------------------------------------------------

  List<Widget> _buildFieldOverlays(double scale, double canvasWidthPx) {
    final widgets = <Widget>[];
    for (final tag in widget.design.textTags) {
      final layout = tag.layout;
      if (layout == null) continue; // desain lama tanpa layout tersimpan
      widgets.add(_textOverlay(tag, layout, scale, canvasWidthPx));
    }
    for (final tag in widget.design.imageTags) {
      final layout = tag.layout;
      if (layout == null) continue;
      widgets.add(_imageOverlay(tag, layout, scale));
    }
    return widgets;
  }

  Widget _textOverlay(
    DesignPlaceholderTag tag,
    DesignTagLayout layout,
    double scale,
    double canvasWidthPx,
  ) {
    final fontPx = (layout.fontSize ?? 24) * scale;
    final isEditing = _editingKey == tag.key;
    final xPx = layout.x * scale;

    // Lebar box edit dari ukuran elemen asli (tersimpan sejak builder) kalau
    // ada — supaya box edit inline persis sama posisi/lebarnya dengan kotak
    // teks di kanvas builder. Heuristik lama (fraksi lebar kanvas) hanya
    // fallback untuk tag lama yang belum menyimpan width.
    final double boxW;
    double left;
    final TextAlign align;
    switch (layout.anchor) {
      case 'middle':
        boxW = layout.width ?? canvasWidthPx * 0.86;
        left = xPx - boxW / 2;
        align = TextAlign.center;
        break;
      case 'end':
        boxW = layout.width ?? canvasWidthPx * 0.6;
        left = xPx - boxW;
        align = TextAlign.right;
        break;
      default: // start
        boxW = layout.width ?? canvasWidthPx * 0.6;
        left = xPx;
        align = TextAlign.left;
    }
    if (left < 0) left = 0;
    if (left + boxW > canvasWidthPx) left = canvasWidthPx - boxW;

    final height = fontPx * 1.4;
    final top = (layout.y * scale) - fontPx * 1.05;

    return Positioned(
      left: left,
      top: top < 0 ? 0 : top,
      width: boxW,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _startTextEdit(tag.key),
        child: isEditing
            ? Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  border: Border.all(color: _accent, width: 1.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.center,
                child: TextField(
                  controller: _editController,
                  focusNode: _editFocus,
                  maxLines: 1,
                  textAlign: align,
                  cursorColor: _accent,
                  cursorWidth: 1.4,
                  style: TextStyle(
                    fontSize: (fontPx * 0.82).clamp(9.0, 60.0),
                    color: Colors.black87,
                    height: 1.0,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    border: InputBorder.none,
                  ),
                  textInputAction: TextInputAction.done,
                  onChanged: (v) => _onTextChanged(tag.key, v),
                  onSubmitted: (_) => _finishInteraction(),
                  onEditingComplete: _finishInteraction,
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }

  Widget _imageOverlay(
    DesignPlaceholderTag tag,
    DesignTagLayout layout,
    double scale,
  ) {
    final selected = _selectedImageKey == tag.key;
    final hasImage = (_values[tag.key] ?? '').isNotEmpty;
    final w = (layout.width ?? 0) * scale;

    Color borderColor;
    double borderWidth;
    if (selected) {
      borderColor = _accent;
      borderWidth = 2;
    } else if (hasImage) {
      borderColor = Colors.transparent;
      borderWidth = 1;
    } else {
      borderColor = Colors.black26;
      borderWidth = 1.2;
    }

    return Positioned(
      left: layout.x * scale,
      top: layout.y * scale,
      width: w,
      height: (layout.height ?? 0) * scale,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectImage(tag.key),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: borderColor, width: borderWidth),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (!hasImage)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: (w * 0.16).clamp(20.0, 44.0),
                      color: Colors.black45,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Ketuk untuk tambah foto',
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            if (selected)
              Positioned(
                left: 0,
                right: 0,
                bottom: 6,
                child: Center(child: _imageActionBar(tag.key, hasImage)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _imageActionBar(String key, bool hasImage) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _imageActionButton(Icons.photo_library_outlined, 'Ganti',
                () => _changePhoto(key)),
            _imageActionButton(
              Icons.crop,
              'Crop',
              hasImage ? () => _cropPhoto(key) : null,
            ),
            _imageActionButton(
              Icons.restart_alt,
              'Reset',
              hasImage ? () => _resetPhoto(key) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageActionButton(IconData icon, String label, VoidCallback? onTap) {
    final enabled = onTap != null;
    final color = enabled ? _accent : Colors.grey.shade400;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Export / share
  // ---------------------------------------------------------------------------

  Future<void> _prepareCapture() async {
    if (_editingKey != null || _selectedImageKey != null) {
      setState(() {
        _editingKey = null;
        _selectedImageKey = null;
      });
      _editFocus.unfocus();
    }
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _handleExport(OutputFormat format) async {
    setState(() => _busy = true);
    try {
      await _prepareCapture();
      final bytes = await _screenshotController.capture(pixelRatio: 3);
      if (bytes == null) {
        throw Exception('Gagal mengambil gambar preview.');
      }

      final GeneratedOutput output;
      switch (format) {
        case OutputFormat.png:
          output =
              await _exportService.exportSavedDesignPng(bytes, widget.design);
          break;
        case OutputFormat.jpg:
          output =
              await _exportService.exportSavedDesignJpg(bytes, widget.design);
          break;
        case OutputFormat.pdf:
          output =
              await _exportService.exportSavedDesignPdf(bytes, widget.design);
          break;
      }

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OutputSuccessPage(output: output)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseFormat() async {
    final format = await OutputFormatSheet.show(context, accentColor: _accent);
    if (format != null) {
      await _handleExport(format);
    }
  }

  /// Persist final (mode [SavedDesignPreviewPage.isNewTemplate]). Menyimpan
  /// [widget.design] apa adanya (tag `{{...}}` asli) — nilai contoh yang
  /// diketik/di-upload di halaman ini hanya untuk pratinjau, tidak ikut
  /// tersimpan, supaya template tetap generik dan bisa dipakai ulang.
  Future<void> _saveNewTemplate() async {
    setState(() => _busy = true);
    try {
      await DesignRepositoryHolder.instance.saveDesign(widget.design);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan template: $e')),
      );
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }

    if (!mounted) return;
    final categoryLabel = categoryLabelForKey(widget.design.category);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Template "${widget.design.name}" disimpan ke kategori $categoryLabel.',
        ),
      ),
    );
    // Kembali ke akar (Studio Home) — sama seperti pola di OutputSuccessPage.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _quickShare() async {
    setState(() => _busy = true);
    try {
      await _prepareCapture();
      final bytes = await _screenshotController.capture(pixelRatio: 3);
      if (bytes == null) throw Exception('Gagal mengambil gambar preview.');
      final output =
          await _exportService.exportSavedDesignPng(bytes, widget.design);
      await _shareService.shareOutput(output);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Share gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Blasting (bulk export per-value field dropdown)
  // ---------------------------------------------------------------------------

  Future<void> _startBlasting() async {
    if (_blastOptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Desain ini tidak punya field dropdown untuk blasting.',
          ),
        ),
      );
      return;
    }

    final fieldOption = await BlastFieldPickerSheet.show(
      context,
      options: _blastOptions,
      accentColor: _accent,
    );
    if (fieldOption == null || !mounted) return;

    final selectedRows = await BlastValuePickerSheet.show(
      context,
      option: fieldOption,
      accentColor: _accent,
    );
    if (selectedRows == null || selectedRows.isEmpty || !mounted) return;

    final format = await OutputFormatSheet.show(context, accentColor: _accent);
    if (format == null || !mounted) return;

    await _runBlastExport(fieldOption, selectedRows, format);
  }

  Future<void> _runBlastExport(
    BlastFieldOption fieldOption,
    List<Map<String, dynamic>> rows,
    OutputFormat format,
  ) async {
    final repo = DatabaseTagRepository.instance;
    final tagsByKodeTag = {
      for (final tag in widget.design.textTags) tag.key: tag,
    };
    final derivedFields = repo.schema.where(
      (s) =>
          s.sumberData == DataTagSourceKind.derived &&
          s.dependsOn == fieldOption.tagDef.kodeTag,
    );

    setState(() {
      _busy = true;
      _blastProgress = (0, rows.length);
    });

    final results = <GeneratedOutput>[];
    try {
      for (var i = 0; i < rows.length; i++) {
        final row = rows[i];
        final selectedValueId =
            row[fieldOption.tagDef.valueField]?.toString() ?? '';
        final label = row[fieldOption.tagDef.labelField]?.toString() ?? '';

        setState(() {
          _values[fieldOption.formKey] = label;
          for (final derived in derivedFields) {
            final tag = tagsByKodeTag[derived.kodeTag];
            if (tag != null) {
              _values[tag.key] =
                  repo.derivedValue(derived, selectedValueId) ?? '';
            }
          }
          _blastProgress = (i + 1, rows.length);
        });

        await _prepareCapture();
        final bytes = await _screenshotController.capture(pixelRatio: 3);
        if (bytes == null) {
          throw Exception('Gagal mengambil gambar preview untuk $label.');
        }

        final output = await _exportService.exportSavedDesignVariant(
          bytes,
          widget.design,
          format,
          variantLabel: label,
        );
        results.add(output);
      }

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BulkOutputSuccessPage(outputs: results),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Blasting gagal: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _blastProgress = null;
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final svgContent = _buildSvg();

    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      appBar: AppBar(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Preview Desain',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_blastOptions.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.dynamic_feed_rounded),
              tooltip: 'Blasting',
              onPressed: _busy ? null : _startBlasting,
            ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(
                  _outputSizeLabel,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(4),
                  clipBehavior: Clip.antiAlias,
                  child: AspectRatio(
                    aspectRatio:
                        widget.design.outputWidth / widget.design.outputHeight,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final canvasWidthPx = constraints.maxWidth;
                        final scale = canvasWidthPx / widget.design.outputWidth;
                        return Stack(
                          children: [
                            // Lapisan gambar (di-capture untuk export).
                            Screenshot(
                              controller: _screenshotController,
                              child: SvgPicture.string(
                                svgContent,
                                fit: BoxFit.contain,
                              ),
                            ),
                            // Penangkap tap area kosong -> selesai edit.
                            Positioned.fill(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _finishInteraction,
                                child: const SizedBox.expand(),
                              ),
                            ),
                            ..._buildFieldOverlays(scale, canvasWidthPx),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.touch_app_outlined, size: 18, color: _accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _hasEditableFields
                            ? (widget.isNewTemplate
                                ? 'Ini pratinjau template Anda — isi teks/foto '
                                    'contoh untuk mengecek tampilan, lalu ketuk '
                                    'Simpan untuk menyimpan template.'
                                : 'Ketuk teks untuk mengedit langsung di kanvas, '
                                    'atau ketuk foto untuk ganti/crop/reset.')
                            : (widget.isNewTemplate
                                ? 'Template belum punya placeholder teks/gambar. '
                                    'Ketuk Simpan untuk menyimpan.'
                                : 'File hasil export tersimpan di HP Anda.'),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
          if (_busy)
            Container(
              color: Colors.black26,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    if (_blastProgress != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Membuat file ${_blastProgress!.$1} dari '
                          '${_blastProgress!.$2}...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _quickShare,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _accent,
                      side: BorderSide(color: _accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _busy
                        ? null
                        : (widget.isNewTemplate
                            ? _saveNewTemplate
                            : _chooseFormat),
                    icon: Icon(
                      widget.isNewTemplate
                          ? Icons.save_outlined
                          : Icons.download_outlined,
                    ),
                    label: Text(widget.isNewTemplate ? 'Simpan' : 'Export'),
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
            ],
          ),
        ),
      ),
    );
  }
}
