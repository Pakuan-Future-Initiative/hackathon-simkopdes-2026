import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Helper memilih foto dari galeri lalu mengonversinya menjadi data URI
/// base64 (`data:image/jpeg;base64,...`) — format yang langsung bisa
/// disisipkan sebagai nilai placeholder gambar di SVG.
class ImageDataUriPicker {
  const ImageDataUriPicker();

  static final ImagePicker _picker = ImagePicker();

  /// Pixel transparan 1x1 — fallback aman untuk placeholder foto yang
  /// belum diisi, supaya SVG tetap valid untuk dirender.
  static const String emptyPlaceholder =
      'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1'
      'HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

  Future<String?> pickAsDataUri() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1440,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final mime = picked.name.toLowerCase().endsWith('.png')
        ? 'image/png'
        : 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }

  /// Decode data URI menjadi bytes untuk ditampilkan sebagai preview lokal.
  /// Null jika bukan data URI valid (mis. kosong atau placeholder).
  static Uint8List? decode(String? dataUri) {
    if (dataUri == null || dataUri.isEmpty) return null;
    final commaIndex = dataUri.indexOf(',');
    if (commaIndex == -1) return null;
    try {
      return base64Decode(dataUri.substring(commaIndex + 1));
    } on FormatException {
      return null;
    }
  }

  /// Deteksi tipe gambar dari magic bytes (PNG vs JPEG). Dipakai saat bytes
  /// tidak berasal dari file (mis. hasil crop) sehingga nama file asli
  /// sudah tidak diketahui lagi.
  static String detectMimeType(Uint8List bytes) {
    final isPng = bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
    return isPng ? 'image/png' : 'image/jpeg';
  }

  /// Bungkus bytes gambar mentah menjadi data URI, mendeteksi tipe MIME
  /// otomatis dari isinya.
  static String bytesToDataUri(Uint8List bytes) {
    final mime = detectMimeType(bytes);
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }
}
