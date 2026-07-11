import 'package:flutter/material.dart';

import 'design_template.dart' show TemplateCategory;
import 'template_canvas.dart';
import 'template_field_def.dart';
import 'template_form_section.dart';

/// Template desain yang sumber datanya adalah file lokal:
/// SVG (desain), JSON (metadata + field), dan PNG (thumbnail katalog).
///
/// Untuk menambah template baru: taruh ketiga file di `assets/templates/`,
/// lalu daftarkan path JSON-nya di `TemplateAssetLoader`. Template akan
/// otomatis tampil di katalog sesuai `category` pada JSON-nya.
class AssetDesignTemplate {
  final String templateId;
  final String templateName;
  final TemplateCategory category;
  final String? subcategory;
  final String description;

  /// Path asset SVG template. Belum dirender di tahap ini — disimpan untuk
  /// tahap berikutnya (form isi data + preview berbasis SVG).
  final String svgAsset;

  final String thumbnailAsset;
  final TemplateCanvas canvas;
  final Color? primaryColor;
  final List<TemplateFieldDef> fields;

  /// Pengelompokan field untuk tampilan form. Kosong jika template belum
  /// mendeklarasikan `form_sections`.
  final List<TemplateFormSection> formSections;

  const AssetDesignTemplate({
    required this.templateId,
    required this.templateName,
    required this.category,
    this.subcategory,
    required this.description,
    required this.svgAsset,
    required this.thumbnailAsset,
    required this.canvas,
    this.primaryColor,
    required this.fields,
    this.formSections = const [],
  });

  factory AssetDesignTemplate.fromJson(Map<String, dynamic> json) {
    final canvasJson = json['canvas'] as Map<String, dynamic>? ?? const {};
    final themeJson = json['theme'] as Map<String, dynamic>?;
    final fieldsJson = json['fields'] as List<dynamic>? ?? const [];
    final formSectionsJson =
        json['form_sections'] as List<dynamic>? ?? const [];

    final category = TemplateCategory.fromLabel(json['category'] as String);
    if (category == null) {
      throw FormatException(
        'Kategori template tidak dikenali: ${json['category']}',
      );
    }

    return AssetDesignTemplate(
      templateId: json['template_id'] as String,
      templateName: json['template_name'] as String,
      category: category,
      subcategory: json['subcategory'] as String?,
      description: json['description'] as String? ?? '',
      svgAsset: json['svg_asset'] as String,
      thumbnailAsset: json['thumbnail_asset'] as String,
      canvas: TemplateCanvas.fromJson(canvasJson),
      primaryColor: _parseHexColor(themeJson?['primary_color'] as String?),
      fields: fieldsJson
          .map((f) => TemplateFieldDef.fromJson(f as Map<String, dynamic>))
          .toList(),
      formSections: formSectionsJson
          .map(
            (s) => TemplateFormSection.fromJson(s as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  static Color? _parseHexColor(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    var value = hex.replaceAll('#', '');
    if (value.length == 6) value = 'FF$value';
    final parsed = int.tryParse(value, radix: 16);
    return parsed == null ? null : Color(parsed);
  }
}
