import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/shape_asset_data.dart';
import '../models/canvas_preset.dart';
import '../models/shape_asset.dart';
import '../models/template_element.dart';
import 'canvas_element_widget.dart';
import 'element_toolbar.dart';

/// Kanvas builder bebas (bukan grid): elemen bisa diletakkan/di-resize ke
/// posisi mana pun (fraksi 0..1 relatif kanvas), tanpa snapping.
///
/// - Drag *badan* elemen = pindah bebas; drag *handle* = resize bebas.
/// - Elemen terpilih menampilkan border, handle resize (kanan, bawah,
///   kanan-bawah), dan toolbar mengambang (Depan / Hapus). Metadata
///   TIDAK diatur di sini lagi — itu terjadi di form setelah tombol Simpan.
class FreeformCanvas extends StatefulWidget {
  final CanvasPreset preset;
  final Color backgroundColor;
  final Uint8List? backgroundImage;
  final List<TemplateElement> elements;
  final String? selectedId;
  final Color accent;
  final ValueChanged<String> onSelect;
  final VoidCallback onBackgroundTap;

  /// Drag pindah selesai: posisi baru (fraksi 0..1, sudah clamp ke kanvas).
  final void Function(String id, double newX, double newY) onMove;

  /// Drag resize selesai: ukuran baru (fraksi 0..1, sudah clamp).
  final void Function(String id, double newW, double newH) onResize;

  final void Function(String id) onBringForward;
  final void Function(String id) onDelete;

  const FreeformCanvas({
    super.key,
    required this.preset,
    required this.backgroundColor,
    required this.backgroundImage,
    required this.elements,
    required this.selectedId,
    required this.accent,
    required this.onSelect,
    required this.onBackgroundTap,
    required this.onMove,
    required this.onResize,
    required this.onBringForward,
    required this.onDelete,
  });

  @override
  State<FreeformCanvas> createState() => _FreeformCanvasState();
}

class _FreeformCanvasState extends State<FreeformCanvas> {
  static const double _handleTouch = 28;
  static const double _handleDot = 16;

  String? _draggingId;
  Offset _dragDelta = Offset.zero;

  String? _resizingId;

  /// Delta ukuran (piksel): dx = lebar, dy = tinggi.
  Offset _resizeDelta = Offset.zero;

  double _minD(double a, double b) => a < b ? a : b;

  double _clampD(double v, double lo, double hi) =>
      hi < lo ? lo : v.clamp(lo, hi);

  ShapeAsset? _shapeOf(TemplateElement el) =>
      el.shapeId == null ? null : ShapeAssetData.byId(el.shapeId!);

  /// Batas min/maks ukuran (fraksi 0..1) — dari [ShapeAsset] bila elemen
  /// shape, atau default longgar untuk placeholder teks/gambar.
  ({double minW, double minH, double maxW, double maxH}) _bounds(
      TemplateElement el) {
    final shape = _shapeOf(el);
    final minW = shape?.minW ?? 0.04;
    final minH = shape?.minH ?? 0.02;
    final maxW = _minD(shape?.maxW ?? 1.0, 1.0 - el.x);
    final maxH = _minD(shape?.maxH ?? 1.0, 1.0 - el.y);
    return (
      minW: minW,
      minH: minH,
      maxW: maxW < minW ? minW : maxW,
      maxH: maxH < minH ? minH : maxH,
    );
  }

  void _endDrag(TemplateElement el, double canvasW, double canvasH) {
    final px = el.x * canvasW + _dragDelta.dx;
    final py = el.y * canvasH + _dragDelta.dy;
    var nx = px / canvasW;
    var ny = py / canvasH;

    nx = _clampD(nx, 0, 1.0 - el.w);
    ny = _clampD(ny, 0, 1.0 - el.h);

    setState(() {
      _draggingId = null;
      _dragDelta = Offset.zero;
    });
    widget.onMove(el.id, nx, ny);
  }

  void _endResize(TemplateElement el, double canvasW, double canvasH) {
    final b = _bounds(el);
    final pw = el.w * canvasW + _resizeDelta.dx;
    final ph = el.h * canvasH + _resizeDelta.dy;
    var nw = pw / canvasW;
    var nh = ph / canvasH;

    nw = _clampD(nw, b.minW, b.maxW);
    nh = _clampD(nh, b.minH, b.maxH);

    setState(() {
      _resizingId = null;
      _resizeDelta = Offset.zero;
    });
    widget.onResize(el.id, nw, nh);
  }

  @override
  Widget build(BuildContext context) {
    final preset = widget.preset;
    final sorted = [...widget.elements]
      ..sort((a, b) => a.zIndex.compareTo(b.zIndex));

    return AspectRatio(
      aspectRatio: preset.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canvasW = constraints.maxWidth;
          final canvasH = constraints.maxHeight;

          // Rect tampilan elemen terpilih (untuk handle + toolbar).
          TemplateElement? selectedEl;
          Rect selectedRect = Rect.zero;

          final elementWidgets = <Widget>[];
          for (final el in sorted) {
            var left = el.x * canvasW;
            var top = el.y * canvasH;
            var width = el.w * canvasW;
            var height = el.h * canvasH;

            if (el.id == _draggingId) {
              left += _dragDelta.dx;
              top += _dragDelta.dy;
            }
            if (el.id == _resizingId) {
              final b = _bounds(el);
              width = (el.w * canvasW + _resizeDelta.dx)
                  .clamp(b.minW * canvasW, b.maxW * canvasW);
              height = (el.h * canvasH + _resizeDelta.dy)
                  .clamp(b.minH * canvasH, b.maxH * canvasH);
            }

            final isSelected = widget.selectedId == el.id;
            if (isSelected) {
              selectedEl = el;
              selectedRect = Rect.fromLTWH(left, top, width, height);
            }

            elementWidgets.add(
              Positioned(
                left: left,
                top: top,
                width: width,
                height: height,
                child: CanvasElementWidget(
                  element: el,
                  accent: widget.accent,
                  isSelected: isSelected,
                  canvasWidthPx: canvasW,
                  onTap: () => widget.onSelect(el.id),
                  onPanStart: () {
                    widget.onSelect(el.id);
                    setState(() {
                      _draggingId = el.id;
                      _dragDelta = Offset.zero;
                    });
                  },
                  onPanUpdate: (delta) =>
                      setState(() => _dragDelta += delta),
                  onPanEnd: () => _endDrag(el, canvasW, canvasH),
                ),
              ),
            );
          }

          return Stack(
            children: [
              // Latar: warna atau gambar upload.
              Positioned.fill(
                child: Container(
                  color: widget.backgroundColor,
                  child: widget.backgroundImage != null
                      ? Image.memory(
                          widget.backgroundImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        )
                      : null,
                ),
              ),
              // Penangkap tap area kosong -> batal pilih.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onBackgroundTap,
                  child: const SizedBox.expand(),
                ),
              ),
              ...elementWidgets,
              if (selectedEl != null) ...[
                ..._resizeHandles(selectedEl, selectedRect, canvasW, canvasH),
                _floatingToolbar(selectedEl, selectedRect, canvasW, canvasH),
              ],
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Handle resize
  // ---------------------------------------------------------------------------

  List<Widget> _resizeHandles(
    TemplateElement el,
    Rect rect,
    double canvasW,
    double canvasH,
  ) {
    return [
      // Tepi kanan (lebar saja).
      _handle(
        centerX: rect.right,
        centerY: rect.center.dy,
        el: el,
        canvasW: canvasW,
        canvasH: canvasH,
        axis: _ResizeAxis.horizontal,
      ),
      // Tepi bawah (tinggi saja).
      _handle(
        centerX: rect.center.dx,
        centerY: rect.bottom,
        el: el,
        canvasW: canvasW,
        canvasH: canvasH,
        axis: _ResizeAxis.vertical,
      ),
      // Pojok kanan-bawah (lebar + tinggi).
      _handle(
        centerX: rect.right,
        centerY: rect.bottom,
        el: el,
        canvasW: canvasW,
        canvasH: canvasH,
        axis: _ResizeAxis.both,
        icon: Icons.open_in_full,
        handleKey: const ValueKey('resize-handle-br'),
      ),
    ];
  }

  Widget _handle({
    required double centerX,
    required double centerY,
    required TemplateElement el,
    required double canvasW,
    required double canvasH,
    required _ResizeAxis axis,
    IconData? icon,
    Key? handleKey,
  }) {
    return Positioned(
      left: centerX - _handleTouch / 2,
      top: centerY - _handleTouch / 2,
      width: _handleTouch,
      height: _handleTouch,
      child: GestureDetector(
        key: handleKey,
        behavior: HitTestBehavior.opaque,
        // Jangan setState di panStart: rebuild saat itu bisa membuang pointer
        // sehingga panUpdate tak pernah terpanggil. Cukup set field; panUpdate
        // pertama yang memicu rebuild.
        onPanStart: (_) {
          _resizingId = el.id;
          _resizeDelta = Offset.zero;
        },
        onPanUpdate: (d) {
          setState(() {
            final dx = axis == _ResizeAxis.vertical ? 0.0 : d.delta.dx;
            final dy = axis == _ResizeAxis.horizontal ? 0.0 : d.delta.dy;
            _resizeDelta += Offset(dx, dy);
          });
        },
        onPanEnd: (_) => _endResize(el, canvasW, canvasH),
        child: Center(
          child: Container(
            width: _handleDot,
            height: _handleDot,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: widget.accent, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: icon == null
                ? null
                : Icon(icon, size: 9, color: widget.accent),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Toolbar mengambang
  // ---------------------------------------------------------------------------

  Widget _floatingToolbar(
    TemplateElement el,
    Rect rect,
    double canvasW,
    double canvasH,
  ) {
    const tbWidth = 2 * 64.0;
    const tbHeight = 52.0;
    const gap = 8.0;

    var left = rect.center.dx - tbWidth / 2;
    final maxLeft = canvasW - tbWidth;
    left = maxLeft <= 0 ? 0 : left.clamp(0.0, maxLeft);

    // Default di atas elemen; jika mepet atas, taruh di bawah.
    var top = rect.top - tbHeight - gap;
    if (top < 0) top = rect.bottom + gap;
    final maxTop = canvasH - tbHeight;
    top = maxTop <= 0 ? 0 : top.clamp(0.0, maxTop);

    return Positioned(
      left: left,
      top: top,
      width: tbWidth,
      height: tbHeight,
      child: ElementFloatingToolbar(
        accent: widget.accent,
        onBringForward: () => widget.onBringForward(el.id),
        onDelete: () => widget.onDelete(el.id),
      ),
    );
  }
}

enum _ResizeAxis { horizontal, vertical, both }
