import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/shape_asset_data.dart';
import '../models/shape_asset.dart';
import '../models/template_element.dart';
import '../services/design_svg_builder.dart' show kDefaultFontSizeFactor;

/// Representasi visual satu [TemplateElement] di kanvas builder.
///
/// Widget ini "dumb": posisi/ukuran diatur oleh [Positioned] milik parent
/// (`FreeformCanvas`); di sini hanya tampilan + gesture (tap & drag).
///
/// Untuk [TemplateElementType.textPlaceholder], label dirender sebagai teks
/// sungguhan dengan ukuran & warna sesuai [TemplateElement.fontSizeFactor]/
/// [TemplateElement.color] — bukan ikon abstrak — supaya perubahan ukuran
/// font & warna langsung terlihat live di kanvas (bukan cuma di preview).
class CanvasElementWidget extends StatelessWidget {
  final TemplateElement element;
  final Color accent;
  final bool isSelected;

  /// Lebar kanvas saat ini (piksel layar) — dipakai mengonversi
  /// [TemplateElement.fontSizeFactor] (fraksi lebar kanvas) ke ukuran font
  /// piksel layar yang benar, sama seperti [DesignSvgBuilder] mengonversinya
  /// ke piksel output.
  final double canvasWidthPx;

  final VoidCallback onTap;
  final VoidCallback onPanStart;
  final ValueChanged<Offset> onPanUpdate;
  final VoidCallback onPanEnd;

  const CanvasElementWidget({
    super.key,
    required this.element,
    required this.accent,
    required this.isSelected,
    required this.canvasWidthPx,
    required this.onTap,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onPanStart: (_) => onPanStart(),
      onPanUpdate: (d) => onPanUpdate(d.delta),
      onPanEnd: (_) => onPanEnd(),
      child: Container(
        decoration: BoxDecoration(
          color: _fillColor(),
          border: Border.all(
            color: isSelected ? accent : Colors.grey.shade500,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(_isCircle() ? 999 : 6),
        ),
        clipBehavior: Clip.antiAlias,
        child: element.type == TemplateElementType.textPlaceholder
            ? _textContent()
            : _placeholderContent(),
      ),
    );
  }

  /// Teks sungguhan (bukan ikon+label) — ukuran & warna live mengikuti
  /// kontrol ukuran/warna font di builder.
  Widget _textContent() {
    final fontPx =
        (element.fontSizeFactor ?? kDefaultFontSizeFactor) * canvasWidthPx;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          _label(),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontPx.clamp(6.0, 300.0),
            fontWeight: FontWeight.w700,
            color: _contentColor(),
          ),
        ),
      ),
    );
  }

  Widget _placeholderContent() {
    final custom = _customShape();
    if (custom != null) {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: SvgPicture.asset(
          custom.svgAssetPath!,
          fit: BoxFit.contain,
          placeholderBuilder: (_) =>
              Icon(custom.icon, size: 22, color: _contentColor()),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_icon(), size: 22, color: _contentColor()),
              const SizedBox(height: 2),
              Text(
                _label(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _contentColor(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shape custom (SVG dari `assets/shapes/`) untuk elemen ini, atau null
  /// kalau elemen bukan shape / bukan shape custom.
  ShapeAsset? _customShape() {
    if (element.type != TemplateElementType.shape) return null;
    final asset = ShapeAssetData.byId(element.shapeId ?? '');
    return (asset != null && asset.isCustomSvg) ? asset : null;
  }

  bool _isCircle() =>
      element.type == TemplateElementType.shape &&
      element.shapeId == 'circle_badge';

  Color _fillColor() {
    // Shape custom bawa artwork sendiri — tidak perlu wash warna latar yang
    // bisa bikin artwork asli jadi kotor.
    if (_customShape() != null) return Colors.transparent;
    if (element.color != null) {
      return Color(element.color!).withValues(alpha: 0.18);
    }
    switch (element.type) {
      case TemplateElementType.shape:
        return accent.withValues(alpha: 0.10);
      case TemplateElementType.textPlaceholder:
        return Colors.blueGrey.withValues(alpha: 0.06);
      case TemplateElementType.imagePlaceholder:
        return Colors.grey.withValues(alpha: 0.12);
    }
  }

  Color _contentColor() {
    if (element.color != null) return Color(element.color!);
    switch (element.type) {
      case TemplateElementType.shape:
        return accent;
      case TemplateElementType.textPlaceholder:
        // Sama dengan default warna teks di DesignSvgBuilder (0xFF111827)
        // supaya tampilan kanvas builder konsisten dengan hasil render.
        return const Color(0xFF111827);
      case TemplateElementType.imagePlaceholder:
        return Colors.grey.shade700;
    }
  }

  IconData _icon() {
    switch (element.type) {
      case TemplateElementType.shape:
        return ShapeAssetData.byId(element.shapeId ?? '')?.icon ??
            Icons.crop_square;
      case TemplateElementType.textPlaceholder:
        return Icons.text_fields;
      case TemplateElementType.imagePlaceholder:
        return Icons.image_outlined;
    }
  }

  String _label() {
    if (element.fieldKey != null) return element.fieldKey!;
    if (element.label != null) return element.label!;
    switch (element.type) {
      case TemplateElementType.shape:
        return ShapeAssetData.byId(element.shapeId ?? '')?.name ?? 'Shape';
      case TemplateElementType.textPlaceholder:
        return 'Teks';
      case TemplateElementType.imagePlaceholder:
        return 'Gambar';
    }
  }
}
