import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:screenshot/screenshot.dart';

import '../databasetag/models/data_tag_field.dart';
import '../databasetag/services/database_tag_repository.dart';
import '../models/asset_design_template.dart';
import '../models/generated_output.dart';
import '../models/template_field_def.dart';
import '../services/local_export_service.dart';
import '../services/local_share_service.dart';
import '../utils/image_data_uri.dart';
import '../utils/template_accent.dart';
import '../widgets/blast_field_picker_sheet.dart';
import '../widgets/blast_value_picker_sheet.dart';
import '../widgets/output_format_sheet.dart';
import 'bulk_output_success_page.dart';
import 'crop_photo_page.dart';
import 'output_success_page.dart';

/// Preview + editor kanvas untuk template berbasis asset (SVG/JSON/PNG).
///
/// UX-nya menyamai editor kanvas gaya Surat: teks diedit *inline* langsung di
/// posisinya (ketuk teks -> muncul TextField di tempat), dan foto berupa
/// *frame* di dalam kanvas (ketuk -> aksi Ganti/Crop/Reset). Tidak ada ikon
/// pensil/kamera mengambang maupun bottom sheet edit per-field.
///
/// SVG tetap dipakai sebagai lapisan gambar (agar warna teks, font, dan desain
/// tetap sesuai serta hasil export tajam). Field yang sedang diedit dikosongkan
/// sementara di SVG sehingga hanya TextField inline yang terlihat.
class TemplateSvgPreviewPage extends StatefulWidget {
  final AssetDesignTemplate template;
  final Map<String, String> initialValues;

  const TemplateSvgPreviewPage({
    super.key,
    required this.template,
    required this.initialValues,
  });

  @override
  State<TemplateSvgPreviewPage> createState() =>
      _TemplateSvgPreviewPageState();
}

class _TemplateSvgPreviewPageState extends State<TemplateSvgPreviewPage> {
  Color get _accent => getTemplateAccent(widget.template);

  final ImageDataUriPicker _imagePicker = const ImageDataUriPicker();
  final ScreenshotController _screenshotController = ScreenshotController();
  final LocalExportService _exportService = const LocalExportService();
  final LocalShareService _shareService = const LocalShareService();

  // Controller & focus tunggal untuk teks yang sedang diedit inline.
  final TextEditingController _editController = TextEditingController();
  final FocusNode _editFocus = FocusNode();

  late Map<String, String> _values;
  late final Future<String> _rawSvgFuture;

  /// Key field teks yang sedang diedit inline (null = tidak ada).
  String? _editingKey;

  /// Key field gambar yang sedang dipilih (menampilkan border + aksi).
  String? _selectedImageKey;

  bool _busy = false;

  /// Progres bulk export "Blasting" (file ke berapa dari total), null kalau
  /// sedang bukan proses blasting.
  (int, int)? _blastProgress;

  /// Field template yang eligible untuk Blasting (kode_tag-nya `sumber_data:
  /// list`), diisi async begitu `DatabaseTagRepository` siap.
  List<BlastFieldOption> _blastOptions = [];

  @override
  void initState() {
    super.initState();
    _values = Map.of(widget.initialValues);
    _rawSvgFuture = rootBundle.loadString(widget.template.svgAsset);
    _loadBlastOptions();
  }

  Future<void> _loadBlastOptions() async {
    final repo = DatabaseTagRepository.instance;
    await repo.ensureLoaded();

    final options = <BlastFieldOption>[];
    for (final field in widget.template.fields) {
      final tagDef = repo.byKodeTag(field.tag);
      if (tagDef != null && tagDef.sumberData == DataTagSourceKind.list) {
        options.add(
          BlastFieldOption(
            formKey: field.key,
            fieldLabel: field.label,
            tagDef: tagDef,
          ),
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
      widget.template.fields.any((f) => f.layout != null);

  // ---------------------------------------------------------------------------
  // Render SVG (dengan placeholder tersubstitusi). Field yang sedang diedit
  // dikosongkan agar tidak dobel dengan TextField inline.
  // ---------------------------------------------------------------------------

  String _buildSvg(String rawSvg) {
    var svg = rawSvg;
    for (final field in widget.template.fields) {
      final rawValue = _values[field.key] ?? '';
      final value = (field.type == 'text' && field.key == _editingKey)
          ? '' // sembunyikan teks yang sedang diedit inline
          : rawValue;
      final replacement = field.type == 'image'
          ? (value.isEmpty ? ImageDataUriPicker.emptyPlaceholder : value)
          : _escapeXml(value);
      svg = svg.replaceAll(field.placeholder, replacement);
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
    // Update langsung; SVG akan menampilkan nilai baru setelah selesai edit.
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
    for (final field in widget.template.fields) {
      final layout = field.layout;
      if (layout == null) continue;
      if (field.type == 'image') {
        widgets.add(_imageOverlay(field, layout, scale));
      } else {
        widgets.add(_textOverlay(field, layout, scale, canvasWidthPx));
      }
    }
    return widgets;
  }

  Widget _textOverlay(
    TemplateFieldDef field,
    TemplateFieldLayout layout,
    double scale,
    double canvasWidthPx,
  ) {
    final fontPx = (layout.fontSize ?? 24) * scale;
    final isEditing = _editingKey == field.key;
    final xPx = layout.x * scale;

    // Perkiraan kotak edit dari anchor SVG (start/middle/end).
    final double boxW;
    double left;
    final TextAlign align;
    switch (layout.anchor) {
      case 'middle':
        boxW = canvasWidthPx * 0.86;
        left = xPx - boxW / 2;
        align = TextAlign.center;
        break;
      case 'end':
        boxW = canvasWidthPx * 0.6;
        left = xPx - boxW;
        align = TextAlign.right;
        break;
      default: // start
        boxW = canvasWidthPx * 0.6;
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
        onTap: () => _startTextEdit(field.key),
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
                  onChanged: (v) => _onTextChanged(field.key, v),
                  onSubmitted: (_) => _finishInteraction(),
                  onEditingComplete: _finishInteraction,
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }

  Widget _imageOverlay(
    TemplateFieldDef field,
    TemplateFieldLayout layout,
    double scale,
  ) {
    final selected = _selectedImageKey == field.key;
    final hasImage = (_values[field.key] ?? '').isNotEmpty;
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
        onTap: () => _selectImage(field.key),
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
                child: Center(child: _imageActionBar(field.key, hasImage)),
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

  /// Bersihkan status edit/seleksi sebelum capture agar TextField/border tidak
  /// ikut ter-render.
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
          output = await _exportService.exportAssetPng(bytes, widget.template);
          break;
        case OutputFormat.jpg:
          output = await _exportService.exportAssetJpg(bytes, widget.template);
          break;
        case OutputFormat.pdf:
          output = await _exportService.exportAssetPdf(bytes, widget.template);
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

  Future<void> _quickShare() async {
    setState(() => _busy = true);
    try {
      await _prepareCapture();
      final bytes = await _screenshotController.capture(pixelRatio: 3);
      if (bytes == null) throw Exception('Gagal mengambil gambar preview.');
      final output = await _exportService.exportAssetPng(bytes, widget.template);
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
            'Template ini tidak punya field dropdown untuk blasting.',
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
    final fieldsByTag = {
      for (final f in widget.template.fields)
        if (f.tag != null) f.tag!: f,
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
            final templateField = fieldsByTag[derived.kodeTag];
            if (templateField != null) {
              _values[templateField.key] =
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

        final output = await _exportService.exportAssetVariant(
          bytes,
          widget.template,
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
      body: FutureBuilder<String>(
        future: _rawSvgFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Gagal memuat template.'));
          }

          final svgContent = _buildSvg(snapshot.data!);

          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: Text(
                      widget.template.canvas.outputSizeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(4),
                      clipBehavior: Clip.antiAlias,
                      child: AspectRatio(
                        aspectRatio: widget.template.canvas.aspectRatio,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final canvasWidthPx = constraints.maxWidth;
                            final scale =
                                canvasWidthPx / widget.template.canvas.width;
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
                                ? 'Ketuk teks untuk mengedit langsung di kanvas, '
                                    'atau ketuk foto untuk ganti/crop/reset.'
                                : 'File hasil export tersimpan di HP Anda.',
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
          );
        },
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
                    onPressed: _busy ? null : _chooseFormat,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Export'),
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
