import 'dart:io';

import 'package:flutter/material.dart';

import '../models/canvas_editable_element.dart';
import '../models/design_template.dart';
import '../utils/template_accent.dart';
import 'canvas_layout_factory.dart';

/// Kanvas preview yang bisa diedit *inline*.
///
/// Widget ini "dumb"/controlled: seluruh state (elemen, data teks, elemen
/// terpilih, mode edit, mode tukar) dikelola oleh parent
/// ([TemplatePreviewPage]) dan diberikan lewat parameter. Ini memudahkan
/// parent membersihkan seleksi sebelum capture/export.
///
/// Hanya memakai widget bawaan Flutter (Stack, Positioned, GestureDetector,
/// TextField, FocusNode) — tanpa package berat.
class EditableCanvas extends StatelessWidget {
  final DesignTemplate template;
  final List<CanvasEditableElement> elements;
  final Map<String, String> textData;
  final Map<String, File?> imageData;

  /// Id elemen yang sedang dipilih (border tipis).
  final String? selectedElementId;

  /// Id elemen teks yang sedang dalam mode inline-edit (jadi TextField).
  final String? editingElementId;

  /// Id elemen pertama yang dipilih saat mode tukar (border oranye).
  final String? swapFirstId;

  final TextEditingController editController;
  final FocusNode editFocus;

  final ValueChanged<CanvasEditableElement> onTapElement;
  final VoidCallback onBackgroundTap;
  final void Function(String fieldKey, String value) onTextChanged;
  final VoidCallback onSubmitEditing;

  const EditableCanvas({
    super.key,
    required this.template,
    required this.elements,
    required this.textData,
    required this.imageData,
    required this.selectedElementId,
    required this.editingElementId,
    required this.swapFirstId,
    required this.editController,
    required this.editFocus,
    required this.onTapElement,
    required this.onBackgroundTap,
    required this.onTextChanged,
    required this.onSubmitEditing,
  });

  Color get _color => getMockTemplateAccent(template);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: template.canvasFormat.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);

          // Gabungkan dekorasi + elemen editable lalu urutkan berdasarkan z
          // agar tumpukan (mis. gradient di atas foto, di bawah teks) benar.
          // [seq] menjaga urutan asli untuk item ber-z sama (sort tak stabil).
          final layers = <({int z, int seq, Widget child})>[];
          var seq = 0;
          for (final deco
              in CanvasLayoutFactory.decorations(template.category, _color, size)) {
            layers.add((z: deco.z, seq: seq++, child: deco.child));
          }
          for (final el in elements) {
            layers.add((
              z: el.zIndex,
              seq: seq++,
              child: Positioned(
                left: el.x * size.width,
                top: el.y * size.height,
                width: el.w * size.width,
                height: el.h * size.height,
                child: _ElementView(
                  element: el,
                  canvasWidth: size.width,
                  color: _color,
                  value: textData[el.fieldKey] ?? '',
                  image: imageData[el.fieldKey],
                  isSelected: selectedElementId == el.id,
                  isEditing: editingElementId == el.id,
                  isSwapFirst: swapFirstId == el.id,
                  editController: editController,
                  editFocus: editFocus,
                  onTap: () => onTapElement(el),
                  onChanged: (v) => onTextChanged(el.fieldKey, v),
                  onSubmit: onSubmitEditing,
                ),
              ),
            ));
          }
          layers.sort((a, b) {
            final byZ = a.z.compareTo(b.z);
            return byZ != 0 ? byZ : a.seq.compareTo(b.seq);
          });

          return Stack(
            fit: StackFit.expand,
            children: [
              // Penangkap tap area kosong -> selesai edit / batal pilih.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBackgroundTap,
                  child: const SizedBox.expand(),
                ),
              ),
              for (final layer in layers) layer.child,
            ],
          );
        },
      ),
    );
  }
}

class _ElementView extends StatelessWidget {
  final CanvasEditableElement element;
  final double canvasWidth;
  final Color color;
  final String value;
  final File? image;
  final bool isSelected;
  final bool isEditing;
  final bool isSwapFirst;
  final TextEditingController editController;
  final FocusNode editFocus;
  final VoidCallback onTap;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  const _ElementView({
    required this.element,
    required this.canvasWidth,
    required this.color,
    required this.value,
    required this.image,
    required this.isSelected,
    required this.isEditing,
    required this.isSwapFirst,
    required this.editController,
    required this.editFocus,
    required this.onTap,
    required this.onChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    // Warna border sesuai state: swap = oranye, selected/edit = warna tema.
    Border? border;
    if (isSwapFirst) {
      border = Border.all(color: Colors.orange, width: 2);
    } else if (isEditing || isSelected) {
      border = Border.all(color: color, width: 1.4);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: border,
          color: (isSelected && element.isText && !isEditing)
              ? color.withValues(alpha: 0.06)
              : null,
        ),
        child: element.isText ? _buildText(context) : _buildImage(context),
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    final style = CanvasLayoutFactory.resolveStyle(
        element.textStyleType, color, canvasWidth);

    if (isEditing) {
      return TextField(
        controller: editController,
        focusNode: editFocus,
        maxLines: element.maxLines > 1 ? element.maxLines : 1,
        minLines: 1,
        expands: false,
        textAlign: element.textAlign,
        style: style,
        cursorColor: color,
        cursorWidth: 1.4,
        keyboardType:
            element.maxLines > 1 ? TextInputType.multiline : TextInputType.text,
        textInputAction:
            element.maxLines > 1 ? TextInputAction.newline : TextInputAction.done,
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          border: InputBorder.none,
          filled: false,
        ),
        onChanged: onChanged,
        onSubmitted: (_) => onSubmit(),
        onEditingComplete: onSubmit,
      );
    }

    return Align(
      alignment: _alignmentFor(element.textAlign),
      child: Text(
        value.isEmpty ? ' ' : value,
        textAlign: element.textAlign,
        maxLines: element.maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (image != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.file(image!, fit: BoxFit.cover, width: double.infinity),
      );
    }

    // Frame placeholder. Saat terpilih tampilkan ikon "image" lebih jelas.
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isSelected ? color : Colors.grey.shade400,
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.image : Icons.add_photo_alternate_outlined,
              size: (canvasWidth * 0.08).clamp(18.0, 40.0),
              color: isSelected ? color : Colors.grey.shade600,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                element.imageLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: (canvasWidth * 0.026).clamp(9.0, 14.0),
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Alignment _alignmentFor(TextAlign align) {
    switch (align) {
      case TextAlign.center:
        return Alignment.center;
      case TextAlign.right:
        return Alignment.centerRight;
      default:
        return Alignment.centerLeft;
    }
  }
}
