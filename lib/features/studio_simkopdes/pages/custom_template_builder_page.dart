import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/shape_asset_data.dart';
import '../models/canvas_preset.dart';
import '../models/shape_asset.dart';
import '../models/template_element.dart';
import '../services/design_svg_builder.dart';
import '../utils/image_data_uri.dart';
import '../utils/template_accent.dart';
import '../widgets/freeform_canvas.dart';
import '../widgets/shape_store_sheet.dart';
import 'assign_design_metadata_page.dart';

/// Mode pembuatan template kustom.
enum BuilderMode { blank, uploadBackground }

/// Builder template kustom ringan (bukan editor ala Canva).
///
/// Elemen (shape / placeholder teks / placeholder gambar) ditata BEBAS di
/// kanvas (fraksi 0..1, tanpa grid/snap) — drag & resize langsung, posisi
/// akhir selalu pas sama dengan hasil render karena keduanya pakai rumus
/// konversi yang sama ([DesignSvgBuilder]).
///
/// Metadata teks/gambar TIDAK diatur di kanvas — placeholder baru sekadar
/// bernomor urut ("Teks 1", "Gambar 1", dst). Tombol Simpan membuka
/// [AssignDesignMetadataPage] (hubungkan metadata + nama template) dulu,
/// baru [SavedDesignPreviewPage] (mode `isNewTemplate`) untuk mengetes
/// tampilan sebelum benar-benar dipersistensi ke tabel `designs`.
class CustomTemplateBuilderPage extends StatefulWidget {
  final BuilderMode mode;
  final CanvasPreset preset;

  const CustomTemplateBuilderPage({
    super.key,
    required this.mode,
    required this.preset,
  });

  @override
  State<CustomTemplateBuilderPage> createState() =>
      _CustomTemplateBuilderPageState();
}

class _CustomTemplateBuilderPageState extends State<CustomTemplateBuilderPage> {
  static const Color _accent = kDefaultAccent;

  static const List<Color> _bgSwatches = [
    Colors.white,
    Color(0xFFF3F4F6),
    Color(0xFF095666),
    Color(0xFF16A34A),
    Color(0xFFF97316),
    Color(0xFFFDE68A),
    Color(0xFF1F2937),
    Color(0xFFB91C1C),
  ];

  static const double _fontStep = 0.005;
  static const double _fontMin = 0.015;
  static const double _fontMax = 0.15;

  final ImageDataUriPicker _imagePicker = const ImageDataUriPicker();

  final List<TemplateElement> _elements = [];
  Color _backgroundColor = Colors.white;
  Uint8List? _bgBytes;
  String? _selectedId;
  int _nextZ = 1;
  int _idCounter = 0;

  CanvasPreset get _preset => widget.preset;

  @override
  void initState() {
    super.initState();
    if (widget.mode == BuilderMode.uploadBackground) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _uploadBackground());
    }
  }

  String _newId(String prefix) => '${prefix}_${_idCounter++}';

  TemplateElement? get _selected {
    if (_selectedId == null) return null;
    for (final e in _elements) {
      if (e.id == _selectedId) return e;
    }
    return null;
  }

  double _clampD(double v, double lo, double hi) {
    if (hi < lo) return lo;
    return v.clamp(lo, hi);
  }

  int _countOfType(TemplateElementType type) =>
      _elements.where((e) => e.type == type).length;

  /// Posisi awal elemen: rata tengah horizontal, dekat atas.
  ({double x, double y}) _initialPosition(double w) {
    final x = _clampD((1.0 - w) / 2, 0, 1.0 - w);
    return (x: x < 0 ? 0 : x, y: 0.02);
  }

  // ---------------------------------------------------------------------------
  // Tambah elemen
  // ---------------------------------------------------------------------------

  Future<void> _addShape() async {
    final shape = await ShapeStoreSheet.show(context, accent: _accent);
    if (shape == null) return;
    _addShapeElement(shape);
  }

  void _addShapeElement(ShapeAsset shape) {
    final w = _clampD(shape.defaultW, shape.minW, shape.maxW);
    final h = _clampD(shape.defaultH, shape.minH, shape.maxH);
    final pos = _initialPosition(w);
    setState(() {
      final el = TemplateElement(
        id: _newId('shape'),
        type: TemplateElementType.shape,
        x: pos.x,
        y: pos.y,
        w: w,
        h: h,
        zIndex: _nextZ++,
        shapeId: shape.id,
        label: shape.name,
      );
      _elements.add(el);
      _selectedId = el.id;
    });
  }

  void _addPlaceholder(TemplateElementType type) {
    final isImage = type == TemplateElementType.imagePlaceholder;
    final w = 0.5;
    final h = isImage ? 0.3 : _textHeightForFontFactor(kDefaultFontSizeFactor);
    final pos = _initialPosition(w);
    // Nomor urut default ("Teks 1", "Gambar 1", dst) — metadata baru
    // dipetakan belakangan lewat form setelah Simpan.
    final n = _countOfType(type) + 1;
    final label = isImage ? 'Gambar $n' : 'Teks $n';
    setState(() {
      final el = TemplateElement(
        id: _newId(isImage ? 'img' : 'txt'),
        type: type,
        x: pos.x,
        y: pos.y,
        w: w,
        h: h,
        zIndex: _nextZ++,
        label: label,
        fontSizeFactor: isImage ? null : kDefaultFontSizeFactor,
      );
      _elements.add(el);
      _selectedId = el.id;
    });
  }

  // ---------------------------------------------------------------------------
  // Ubah elemen
  // ---------------------------------------------------------------------------

  void _onMove(String id, double nx, double ny) {
    final el = _elements.firstWhere((e) => e.id == id);
    setState(() {
      el.x = nx;
      el.y = ny;
    });
  }

  /// Terapkan ukuran baru (hasil resize handle), clamp ke batas shape &
  /// kanvas agar tidak keluar area.
  void _applyResize(double newW, double newH) {
    final el = _selected;
    if (el == null) return;

    final shape =
        el.shapeId == null ? null : ShapeAssetData.byId(el.shapeId!);
    final minW = shape?.minW ?? 0.04;
    final minH = shape?.minH ?? 0.02;
    final maxW = _clampD(shape?.maxW ?? (1.0 - el.x), 0, 1.0 - el.x);
    final maxH = _clampD(shape?.maxH ?? (1.0 - el.y), 0, 1.0 - el.y);

    setState(() {
      el.w = _clampD(newW, minW, maxW < minW ? minW : maxW);
      el.h = _clampD(newH, minH, maxH < minH ? minH : maxH);
    });
  }

  void _bringForward() {
    final el = _selected;
    if (el == null) return;
    setState(() => el.zIndex = _nextZ++);
  }

  void _deleteSelected() {
    final el = _selected;
    if (el == null) return;
    setState(() {
      _elements.removeWhere((e) => e.id == el.id);
      _selectedId = null;
    });
  }

  // ---------------------------------------------------------------------------
  // Properti teks: ukuran & warna font
  // ---------------------------------------------------------------------------

  bool get _selectedIsText =>
      _selected?.type == TemplateElementType.textPlaceholder;

  /// Tinggi box (fraksi tinggi kanvas) yang pas untuk ukuran font tertentu
  /// (fraksi lebar kanvas) — rumus (fontPx * 1.4) SAMA dengan tinggi box edit
  /// inline di [SavedDesignPreviewPage], supaya box teks di builder selalu
  /// konsisten ukurannya dari sini sampai ke preview.
  double _textHeightForFontFactor(double fontSizeFactor) {
    final fontPx = fontSizeFactor * _preset.outputWidth;
    return (fontPx * 1.4) / _preset.outputHeight;
  }

  void _adjustFontSize(double delta) {
    final el = _selected;
    if (el == null || el.type != TemplateElementType.textPlaceholder) return;
    setState(() {
      final current = el.fontSizeFactor ?? kDefaultFontSizeFactor;
      final newFactor = _clampD(current + delta, _fontMin, _fontMax);
      el.fontSizeFactor = newFactor;

      // Tinggi box ikut menyesuaikan ukuran font baru (naik/turun bareng,
      // bukan diam sendiri).
      final desiredH = _textHeightForFontFactor(newFactor);
      final maxH = _clampD(1.0 - el.y, 0.02, 1.0);
      el.h = _clampD(desiredH, 0.02, maxH);
    });
  }

  Future<void> _pickFontColor() async {
    final el = _selected;
    if (el == null || el.type != TemplateElementType.textPlaceholder) return;
    final current = el.color != null ? Color(el.color!) : Colors.black;
    final picked = await showDialog<Color>(
      context: context,
      builder: (_) => _ColorPickerDialog(initialColor: current, accent: _accent),
    );
    if (picked != null) {
      setState(() => el.color = picked.toARGB32());
    }
  }

  // ---------------------------------------------------------------------------
  // Latar
  // ---------------------------------------------------------------------------

  Future<void> _uploadBackground() async {
    final dataUri = await _imagePicker.pickAsDataUri();
    if (dataUri == null) return;
    final bytes = ImageDataUriPicker.decode(dataUri);
    if (bytes != null) {
      setState(() => _bgBytes = bytes);
    }
  }

  // ---------------------------------------------------------------------------
  // Simpan
  // ---------------------------------------------------------------------------

  /// Simpan: BUKAN persist langsung. Buka [AssignDesignMetadataPage] dulu
  /// (hubungkan metadata tiap kotak teks/gambar + isi nama template), baru
  /// lanjut ke preview. Persistensi sesungguhnya terjadi di tombol Simpan
  /// pada halaman preview (`isNewTemplate`).
  void _goToAssignMetadata() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssignDesignMetadataPage(
          elements: _elements,
          preset: _preset,
          backgroundColor: _backgroundColor,
          backgroundImage: _bgBytes,
        ),
      ),
    );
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
          'Buat Template Baru',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            onPressed: _goToAssignMetadata,
            icon: const Icon(Icons.save_outlined, color: Colors.white),
            label: const Text('Simpan',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text(
              '${_preset.name}  •  ${_preset.outputWidth}×${_preset.outputHeight}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(4),
              clipBehavior: Clip.antiAlias,
              child: FreeformCanvas(
                preset: _preset,
                backgroundColor: _backgroundColor,
                backgroundImage: _bgBytes,
                elements: _elements,
                selectedId: _selectedId,
                accent: _accent,
                onSelect: (id) => setState(() => _selectedId = id),
                onBackgroundTap: () => setState(() => _selectedId = null),
                onMove: _onMove,
                onResize: (id, w, h) => _applyResize(w, h),
                onBringForward: (id) => _bringForward(),
                onDelete: (id) => _deleteSelected(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildAddBar(),
          const SizedBox(height: 14),
          _buildTextPropertiesBar(),
          const SizedBox(height: 14),
          _buildBackgroundControls(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildAddBar() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: _addButton(Icons.category_outlined, 'Shape', _addShape),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _addButton(Icons.text_fields, 'Teks',
                () => _addPlaceholder(TemplateElementType.textPlaceholder)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _addButton(Icons.image_outlined, 'Gambar',
                () => _addPlaceholder(TemplateElementType.imagePlaceholder)),
          ),
        ],
      ),
    );
  }

  Widget _addButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: _accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: _accent, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu properti teks — pengganti posisi "Nama Template" lama: ukuran
  /// font (A-/A+) & warna font (lingkaran, ketuk untuk custom). Aktif hanya
  /// ketika elemen teks sedang dipilih.
  Widget _buildTextPropertiesBar() {
    final el = _selected;
    final enabled = _selectedIsText;
    final fontSizeFactor = enabled
        ? (el!.fontSizeFactor ?? kDefaultFontSizeFactor)
        : kDefaultFontSizeFactor;
    final fontPx = (fontSizeFactor * _preset.outputWidth).round();
    final fontColor =
        enabled && el!.color != null ? Color(el.color!) : Colors.black;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Text(
            'Ukuran Font',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const Spacer(),
          IconButton(
            onPressed: enabled ? () => _adjustFontSize(-_fontStep) : null,
            icon: const Icon(Icons.text_decrease),
            color: _accent,
          ),
          SizedBox(
            width: 46,
            child: Text(
              '${fontPx}px',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: enabled ? Colors.black87 : Colors.grey.shade400,
              ),
            ),
          ),
          IconButton(
            onPressed: enabled ? () => _adjustFontSize(_fontStep) : null,
            icon: const Icon(Icons.text_increase),
            color: _accent,
          ),
          const SizedBox(width: 8),
          const Text(
            'Warna',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            key: const ValueKey('font-color-circle'),
            onTap: enabled ? _pickFontColor : null,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: enabled ? fontColor : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(
                  color: enabled ? Colors.grey.shade400 : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundControls() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Warna Latar',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const Spacer(),
              if (_bgBytes != null)
                TextButton.icon(
                  onPressed: () => setState(() => _bgBytes = null),
                  icon: const Icon(Icons.layers_clear, size: 16),
                  label: const Text('Hapus Background'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _bgSwatches)
                GestureDetector(
                  onTap: () => setState(() => _backgroundColor = c),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _backgroundColor.toARGB32() == c.toARGB32()
                            ? _accent
                            : Colors.grey.shade300,
                        width: _backgroundColor.toARGB32() == c.toARGB32()
                            ? 3
                            : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _uploadBackground,
              icon: const Icon(Icons.image_outlined),
              label: Text(
                _bgBytes == null ? 'Upload Background' : 'Ganti Background',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _accent,
                side: BorderSide(color: _accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog pemilih warna ringan: swatch preset + custom RGB (slider) + hex.
/// Tanpa package tambahan (cuma widget Flutter bawaan).
class _ColorPickerDialog extends StatefulWidget {
  final Color initialColor;
  final Color accent;

  const _ColorPickerDialog({required this.initialColor, required this.accent});

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  static const List<Color> _swatches = [
    Colors.black,
    Color(0xFF374151),
    Colors.white,
    Color(0xFFB91C1C),
    Color(0xFFF97316),
    Color(0xFF16A34A),
    Color(0xFF095666),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
  ];

  late double _r;
  late double _g;
  late double _b;
  late final TextEditingController _hexController;

  Color get _current =>
      Color.fromARGB(255, _r.round(), _g.round(), _b.round());

  String _hexOf(Color c) {
    String two(int v) => v.toRadixString(16).padLeft(2, '0');
    return '${two((c.r * 255).round())}${two((c.g * 255).round())}${two((c.b * 255).round())}'
        .toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _r = widget.initialColor.r * 255;
    _g = widget.initialColor.g * 255;
    _b = widget.initialColor.b * 255;
    _hexController = TextEditingController(text: _hexOf(widget.initialColor));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _applyHex(String value) {
    final clean = value.replaceAll('#', '').trim();
    if (clean.length != 6) return;
    final parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) return;
    setState(() {
      _r = ((parsed >> 16) & 0xFF).toDouble();
      _g = ((parsed >> 8) & 0xFF).toDouble();
      _b = (parsed & 0xFF).toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Warna Font'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _current,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade400),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _swatches)
                  GestureDetector(
                    onTap: () => setState(() {
                      _r = c.r * 255;
                      _g = c.g * 255;
                      _b = c.b * 255;
                      _hexController.text = _hexOf(c);
                    }),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const Text('Custom', style: TextStyle(fontWeight: FontWeight.w700)),
            _rgbSlider('R', _r, (v) => setState(() {
                  _r = v;
                  _hexController.text = _hexOf(_current);
                })),
            _rgbSlider('G', _g, (v) => setState(() {
                  _g = v;
                  _hexController.text = _hexOf(_current);
                })),
            _rgbSlider('B', _b, (v) => setState(() {
                  _b = v;
                  _hexController.text = _hexOf(_current);
                })),
            const SizedBox(height: 8),
            TextField(
              controller: _hexController,
              decoration: const InputDecoration(
                labelText: 'Hex',
                prefixText: '#',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onSubmitted: _applyHex,
              onChanged: _applyHex,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_current),
          style: FilledButton.styleFrom(backgroundColor: widget.accent),
          child: const Text('Pakai'),
        ),
      ],
    );
  }

  Widget _rgbSlider(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 16, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 255,
            activeColor: widget.accent,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 32,
          child: Text(value.round().toString(), textAlign: TextAlign.right),
        ),
      ],
    );
  }
}
