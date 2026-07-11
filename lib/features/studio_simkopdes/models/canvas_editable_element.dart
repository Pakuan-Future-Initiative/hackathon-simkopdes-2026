import 'package:flutter/material.dart';

/// Jenis elemen yang bisa diedit langsung di kanvas preview.
enum CanvasElementType { text, image }

/// Elemen ringan yang bisa diedit inline di [EditableCanvas].
///
/// Posisi memakai koordinat *relatif* terhadap kanvas (0..1) sehingga sama
/// proporsional di layar berapa pun tanpa perlu editor bebas. Untuk tahap ini
/// hanya inline-edit teks dan swap sederhana yang didukung — belum drag bebas.
class CanvasEditableElement {
  /// Id unik elemen di dalam satu kanvas.
  final String id;

  /// Tipe elemen: teks atau gambar.
  final CanvasElementType type;

  /// Kunci data. Untuk teks -> key di map teks; untuk gambar -> key slot gambar.
  final String fieldKey;

  /// Posisi & ukuran relatif kanvas (0..1). Tidak final agar bisa ditukar
  /// posisinya saat mode "Tukar".
  double x;
  double y;
  double w;
  double h;

  /// Urutan tumpuk (semakin besar semakin di atas).
  final int zIndex;

  /// Preset gaya teks (mis. 'title', 'price', 'body'). Opsional.
  final String? textStyleType;

  /// Perataan teks di dalam kotak elemen.
  final TextAlign textAlign;

  /// Maks. baris untuk elemen teks (1 = single line).
  final int maxLines;

  /// Label placeholder untuk elemen gambar (mis. "Foto 1").
  final String imageLabel;

  CanvasEditableElement({
    required this.id,
    required this.type,
    required this.fieldKey,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.zIndex = 0,
    this.textStyleType,
    this.textAlign = TextAlign.left,
    this.maxLines = 1,
    this.imageLabel = 'Foto',
  });

  bool get isText => type == CanvasElementType.text;
  bool get isImage => type == CanvasElementType.image;

  /// Tukar rectangle (posisi + ukuran) dengan elemen lain. Dipakai saat swap
  /// dua elemen gambar.
  void swapRectWith(CanvasEditableElement other) {
    final tx = x, ty = y, tw = w, th = h;
    x = other.x;
    y = other.y;
    w = other.w;
    h = other.h;
    other.x = tx;
    other.y = ty;
    other.w = tw;
    other.h = th;
  }
}
