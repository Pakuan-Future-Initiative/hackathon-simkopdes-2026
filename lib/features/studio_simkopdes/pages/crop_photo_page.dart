import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

/// Halaman atur crop foto.
///
/// Mengembalikan bytes hasil crop lewat `Navigator.pop<Uint8List>()`, atau
/// `null` jika user membatalkan (tombol back). Rasio crop dibiarkan bebas
/// karena posisi/rasio area foto di tiap desain SVG belum tentu sama.
class CropPhotoPage extends StatefulWidget {
  final Uint8List imageBytes;

  const CropPhotoPage({super.key, required this.imageBytes});

  static const Color kAccent = Color(0xFF095666);

  @override
  State<CropPhotoPage> createState() => _CropPhotoPageState();
}

class _CropPhotoPageState extends State<CropPhotoPage> {
  final CropController _controller = CropController();
  bool _cropping = false;

  void _onCropped(CropResult result) {
    switch (result) {
      case CropSuccess(:final croppedImage):
        Navigator.of(context).pop(croppedImage);
      case CropFailure(:final cause):
        setState(() => _cropping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal crop foto: $cause')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: CropPhotoPage.kAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Atur Crop Foto',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _cropping
                ? null
                : () {
                    setState(() => _cropping = true);
                    _controller.crop();
                  },
            child: const Text(
              'Simpan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Crop(
            image: widget.imageBytes,
            controller: _controller,
            baseColor: Colors.black,
            maskColor: Colors.black.withValues(alpha: 0.6),
            onCropped: _onCropped,
            progressIndicator: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
          if (_cropping)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: const Text(
            'Geser sudut kotak untuk mengatur area crop',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
        ),
      ),
    );
  }
}
