import 'dart:io';

import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';

import '../models/canvas_editable_element.dart';
import '../models/design_template.dart';
import '../models/generated_output.dart';
import '../models/koperasi_profile.dart';
import '../services/local_export_service.dart';
import '../services/local_share_service.dart';
import '../utils/template_accent.dart';
import '../widgets/canvas_layout_factory.dart';
import '../widgets/editable_canvas.dart';
import '../widgets/output_format_sheet.dart';
import 'output_success_page.dart';

/// Halaman preview + editor kanvas ringan.
///
/// Editing dilakukan langsung di kanvas (inline TextField), bukan lewat form
/// atau bottom sheet. Kanvas dibungkus [Screenshot] agar bisa di-capture; toolbar
/// dan seleksi berada di luar area capture, dan seleksi dibersihkan sebelum
/// export supaya border/TextField tidak ikut ter-render.
class TemplatePreviewPage extends StatefulWidget {
  final DesignTemplate template;
  final KoperasiProfile profile;
  final File? photo;

  const TemplatePreviewPage({
    super.key,
    required this.template,
    required this.profile,
    this.photo,
  });

  @override
  State<TemplatePreviewPage> createState() => _TemplatePreviewPageState();
}

class _TemplatePreviewPageState extends State<TemplatePreviewPage> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final LocalExportService _exportService = const LocalExportService();
  final LocalShareService _shareService = const LocalShareService();

  // Controller & focus tunggal yang dipakai ulang untuk elemen yang sedang
  // diedit (hemat memori di HP spek rendah).
  final TextEditingController _editController = TextEditingController();
  final FocusNode _editFocus = FocusNode();

  // ---- Data & state kanvas ----
  late final Map<String, String> _textData;
  late final List<CanvasEditableElement> _elements;
  final Map<String, File?> _imageData = {};

  String? _selectedElementId;
  String? _editingElementId;
  bool _swapMode = false;
  String? _selectedSwapElementId;

  bool _busy = false;

  Color get _color => getMockTemplateAccent(widget.template);

  @override
  void initState() {
    super.initState();
    final category = widget.template.category;
    _textData = CanvasLayoutFactory.initialText(category, widget.profile);
    _elements = CanvasLayoutFactory.elements(category);

    // Seed foto dari form (jika ada) ke slot gambar pertama.
    if (widget.photo != null) {
      final firstImage = _elements
          .where((e) => e.isImage)
          .cast<CanvasEditableElement?>()
          .firstWhere((_) => true, orElse: () => null);
      if (firstImage != null) {
        _imageData[firstImage.fieldKey] = widget.photo;
      }
    }
  }

  @override
  void dispose() {
    _editController.dispose();
    _editFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Interaksi elemen
  // ---------------------------------------------------------------------------

  void _onTapElement(CanvasEditableElement el) {
    if (_swapMode) {
      _handleSwapTap(el);
      return;
    }

    setState(() {
      _selectedElementId = el.id;
      if (el.isText) {
        _editingElementId = el.id;
        _editController.text = _textData[el.fieldKey] ?? '';
      } else {
        // Gambar: cukup status selected (image_picker menyusul).
        _editingElementId = null;
      }
    });

    if (el.isText) {
      _focusEditor();
    } else {
      _editFocus.unfocus();
    }
  }

  void _onBackgroundTap() {
    if (_editingElementId == null && _selectedElementId == null) return;
    setState(() {
      _editingElementId = null;
      _selectedElementId = null;
    });
    _editFocus.unfocus();
  }

  void _onTextChanged(String fieldKey, String value) {
    // Update data langsung (live) tanpa rebuild penuh agar tetap ringan.
    _textData[fieldKey] = value;
  }

  void _onSubmitEditing() {
    if (_editingElementId == null) return;
    setState(() => _editingElementId = null);
    _editFocus.unfocus();
  }

  void _focusEditor() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _editFocus.requestFocus();
      _editController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _editController.text.length,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Toolbar
  // ---------------------------------------------------------------------------

  void _toolbarEdit() {
    final id = _selectedElementId;
    if (id == null) {
      _snack('Pilih elemen dulu untuk diedit.');
      return;
    }
    final el = _elements.firstWhere((e) => e.id == id);
    if (el.isText) {
      setState(() => _editingElementId = el.id);
      _editController.text = _textData[el.fieldKey] ?? '';
      _focusEditor();
    } else {
      _snack('Slot gambar terpilih. Pilih dari galeri akan tersedia nanti.');
    }
  }

  void _toolbarToggleSwap() {
    setState(() {
      _swapMode = !_swapMode;
      _selectedSwapElementId = null;
      _editingElementId = null;
      if (_swapMode) _selectedElementId = null;
    });
    _editFocus.unfocus();
    if (_swapMode) {
      _snack('Mode Tukar: pilih 2 elemen sejenis untuk ditukar.');
    }
  }

  void _toolbarClearSelection() {
    setState(() {
      _editingElementId = null;
      _selectedElementId = null;
      _selectedSwapElementId = null;
    });
    _editFocus.unfocus();
  }

  void _toolbarDone() {
    setState(() {
      _editingElementId = null;
      _selectedElementId = null;
      _swapMode = false;
      _selectedSwapElementId = null;
    });
    _editFocus.unfocus();
  }

  // ---------------------------------------------------------------------------
  // Logika tukar (swap)
  // ---------------------------------------------------------------------------

  void _handleSwapTap(CanvasEditableElement el) {
    // Elemen pertama belum dipilih.
    if (_selectedSwapElementId == null) {
      setState(() => _selectedSwapElementId = el.id);
      _snack('Elemen pertama dipilih. Pilih elemen kedua.');
      return;
    }

    // Ketuk elemen yang sama -> batalkan pilihan pertama.
    if (_selectedSwapElementId == el.id) {
      setState(() => _selectedSwapElementId = null);
      return;
    }

    final first = _elements.firstWhere((e) => e.id == _selectedSwapElementId);
    final second = el;

    // Jenis berbeda -> tolak & batalkan mode tukar.
    if (first.type != second.type) {
      _snack('Elemen berbeda jenis tidak bisa ditukar');
      _endSwap();
      return;
    }

    setState(() {
      if (first.isText) {
        // Text <-> text: tukar isi teks.
        final tmp = _textData[first.fieldKey] ?? '';
        _textData[first.fieldKey] = _textData[second.fieldKey] ?? '';
        _textData[second.fieldKey] = tmp;
      } else {
        // Image <-> image: tukar posisi slot + konten gambar.
        first.swapRectWith(second);
        final tmpImg = _imageData[first.fieldKey];
        _imageData[first.fieldKey] = _imageData[second.fieldKey];
        _imageData[second.fieldKey] = tmpImg;
      }
    });

    _endSwap();
    _snack('Elemen berhasil ditukar.');
  }

  void _endSwap() {
    setState(() {
      _swapMode = false;
      _selectedSwapElementId = null;
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  // ---------------------------------------------------------------------------
  // Export / share
  // ---------------------------------------------------------------------------

  /// Bersihkan seluruh seleksi/edit sebelum capture agar tidak ikut ter-render.
  Future<void> _clearForCapture() async {
    setState(() {
      _editingElementId = null;
      _selectedElementId = null;
      _swapMode = false;
      _selectedSwapElementId = null;
    });
    _editFocus.unfocus();
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _handleExport(OutputFormat format) async {
    setState(() => _busy = true);
    try {
      await _clearForCapture();
      final bytes = await _screenshotController.capture(pixelRatio: 3);
      if (bytes == null) {
        throw Exception('Gagal mengambil gambar preview.');
      }

      final GeneratedOutput output;
      switch (format) {
        case OutputFormat.png:
          output = await _exportService.exportPng(bytes, widget.template);
          break;
        case OutputFormat.jpg:
          output = await _exportService.exportJpg(bytes, widget.template);
          break;
        case OutputFormat.pdf:
          output = await _exportService.exportPdf(bytes, widget.template);
          break;
      }

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OutputSuccessPage(output: output),
        ),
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
    final format = await OutputFormatSheet.show(context, accentColor: _color);
    if (format != null) {
      await _handleExport(format);
    }
  }

  Future<void> _quickShare() async {
    setState(() => _busy = true);
    try {
      await _clearForCapture();
      final bytes = await _screenshotController.capture(pixelRatio: 3);
      if (bytes == null) throw Exception('Gagal mengambil gambar preview.');
      final output = await _exportService.exportPng(bytes, widget.template);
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
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      appBar: AppBar(
        backgroundColor: _color,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Preview Desain',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(
                  widget.template.outputSize,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 12),
              // Area yang di-capture.
              Center(
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(4),
                  clipBehavior: Clip.antiAlias,
                  child: Screenshot(
                    controller: _screenshotController,
                    child: EditableCanvas(
                      template: widget.template,
                      elements: _elements,
                      textData: _textData,
                      imageData: _imageData,
                      selectedElementId: _selectedElementId,
                      editingElementId: _editingElementId,
                      swapFirstId: _selectedSwapElementId,
                      editController: _editController,
                      editFocus: _editFocus,
                      onTapElement: _onTapElement,
                      onBackgroundTap: _onBackgroundTap,
                      onTextChanged: _onTextChanged,
                      onSubmitEditing: _onSubmitEditing,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _toolbar(),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.touch_app_outlined, size: 18, color: _color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _swapMode
                            ? 'Mode Tukar aktif: ketuk 2 elemen sejenis untuk menukar posisi/isinya.'
                            : 'Ketuk teks di kanvas untuk mengeditnya langsung. '
                                'Ketuk area kosong untuk selesai.',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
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
              child: const Center(child: CircularProgressIndicator()),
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
                      foregroundColor: _color,
                      side: BorderSide(color: _color),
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
                      backgroundColor: _color,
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

  /// Toolbar kecil editor: Edit, Tukar, Hapus pilihan, Selesai.
  Widget _toolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _toolbarButton(
            icon: Icons.edit_outlined,
            label: 'Edit',
            onTap: _toolbarEdit,
          ),
          _toolbarButton(
            icon: Icons.swap_horiz,
            label: 'Tukar',
            active: _swapMode,
            onTap: _toolbarToggleSwap,
          ),
          _toolbarButton(
            icon: Icons.deselect,
            label: 'Hapus',
            onTap: _toolbarClearSelection,
          ),
          _toolbarButton(
            icon: Icons.check_circle_outline,
            label: 'Selesai',
            onTap: _toolbarDone,
          ),
        ],
      ),
    );
  }

  Widget _toolbarButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final fg = active ? Colors.white : _color;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
