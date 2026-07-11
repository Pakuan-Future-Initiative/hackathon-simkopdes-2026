import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/design_template.dart';
import '../models/koperasi_profile.dart';
import '../utils/template_accent.dart';
import '../widgets/export_button.dart';
import '../widgets/studio_text_field.dart';
import 'template_preview_page.dart';

/// Form input data. Auto-fill dari [initialProfile] (Bank Data SIMKOPDES),
/// hanya menampilkan field yang dibutuhkan template.
class TemplateFormPage extends StatefulWidget {
  final DesignTemplate template;
  final KoperasiProfile initialProfile;

  const TemplateFormPage({
    super.key,
    required this.template,
    required this.initialProfile,
  });

  @override
  State<TemplateFormPage> createState() => _TemplateFormPageState();
}

class _TemplateFormPageState extends State<TemplateFormPage> {
  late final Map<TemplateField, TextEditingController> _controllers;
  final ImagePicker _picker = ImagePicker();
  File? _photo;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _controllers = {
      for (final field in widget.template.fields)
        if (field != TemplateField.foto)
          field: TextEditingController(text: _valueFor(field, p)),
    };
  }

  String _valueFor(TemplateField field, KoperasiProfile p) {
    switch (field) {
      case TemplateField.namaKoperasi:
        return p.namaKoperasi;
      case TemplateField.alamat:
        return p.alamat;
      case TemplateField.telepon:
        return p.telepon;
      case TemplateField.namaProduk:
        return p.namaProduk;
      case TemplateField.hargaProduk:
        return p.hargaProduk;
      case TemplateField.deskripsiProduk:
        return p.deskripsiProduk;
      case TemplateField.tanggal:
        return p.tanggal;
      case TemplateField.foto:
        return '';
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1440,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _photo = File(picked.path));
    }
  }

  KoperasiProfile _buildProfile() {
    String read(TemplateField f) =>
        _controllers[f]?.text.trim() ?? _valueFor(f, widget.initialProfile);
    final base = widget.initialProfile;
    return base.copyWith(
      namaKoperasi: _controllers.containsKey(TemplateField.namaKoperasi)
          ? read(TemplateField.namaKoperasi)
          : base.namaKoperasi,
      alamat: _controllers.containsKey(TemplateField.alamat)
          ? read(TemplateField.alamat)
          : base.alamat,
      telepon: _controllers.containsKey(TemplateField.telepon)
          ? read(TemplateField.telepon)
          : base.telepon,
      namaProduk: _controllers.containsKey(TemplateField.namaProduk)
          ? read(TemplateField.namaProduk)
          : base.namaProduk,
      hargaProduk: _controllers.containsKey(TemplateField.hargaProduk)
          ? read(TemplateField.hargaProduk)
          : base.hargaProduk,
      deskripsiProduk: _controllers.containsKey(TemplateField.deskripsiProduk)
          ? read(TemplateField.deskripsiProduk)
          : base.deskripsiProduk,
      tanggal: _controllers.containsKey(TemplateField.tanggal)
          ? read(TemplateField.tanggal)
          : base.tanggal,
    );
  }

  IconData? _iconFor(TemplateField field) {
    switch (field) {
      case TemplateField.namaKoperasi:
        return Icons.storefront_outlined;
      case TemplateField.alamat:
        return Icons.location_on_outlined;
      case TemplateField.telepon:
        return Icons.phone_outlined;
      case TemplateField.namaProduk:
        return Icons.inventory_2_outlined;
      case TemplateField.hargaProduk:
        return Icons.sell_outlined;
      case TemplateField.deskripsiProduk:
        return Icons.notes_outlined;
      case TemplateField.tanggal:
        return Icons.calendar_today_outlined;
      case TemplateField.foto:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.template;
    final color = getMockTemplateAccent(template);
    final textFields =
        template.fields.where((f) => f != TemplateField.foto).toList();
    final usesPhoto =
        template.usesPhoto && template.fields.contains(TemplateField.foto);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Lengkapi Data',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: color, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Data terisi otomatis dari Bank Data SIMKOPDES. '
                    'Ubah teks bila perlu.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          if (usesPhoto) ...[
            _photoPicker(color),
            const SizedBox(height: 16),
          ],
          ...textFields.map(
            (f) => StudioTextField(
              label: f.label,
              controller: _controllers[f]!,
              icon: _iconFor(f),
              maxLines: f == TemplateField.deskripsiProduk ? 3 : 1,
              keyboardType: f == TemplateField.telepon
                  ? TextInputType.phone
                  : TextInputType.text,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ExportButton(
            icon: Icons.visibility_outlined,
            label: 'Lanjut ke Preview',
            color: color,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TemplatePreviewPage(
                    template: template,
                    profile: _buildProfile(),
                    photo: _photo,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _photoPicker(Color color) {
    return GestureDetector(
      onTap: _pickPhoto,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _photo == null ? Colors.grey.shade300 : color,
            width: _photo == null ? 1 : 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _photo == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined,
                      size: 34, color: color),
                  const SizedBox(height: 8),
                  const Text(
                    'Ketuk untuk pilih Foto Produk',
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    '(opsional)',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(_photo!, fit: BoxFit.cover),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Ganti Foto',
                            style: TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
