import 'package:flutter/material.dart';

import '../databasetag/models/data_tag_field.dart';
import '../databasetag/services/database_tag_repository.dart';

/// Status satu field teks/angka/dropdown di form yang sadar kode_tag.
///
/// [tagDef] null berarti `kode_tag` field ini tidak dikenali
/// [DatabaseTagRepository] — field itu jadi isian bebas biasa.
class TagAwareFieldState {
  final String formKey;
  final String label;
  final DataTagField? tagDef;

  /// Dipakai untuk field `text`/`number` (termasuk `derived`, readonly).
  final TextEditingController? controller;

  /// Dipakai untuk field `dropdown` (`sumber_data == list`) — menyimpan
  /// `value_field` dari baris terpilih.
  String? dropdownValue;

  TagAwareFieldState({
    required this.formKey,
    required this.label,
    this.tagDef,
    this.controller,
    this.dropdownValue,
  });

  bool get isDropdown => tagDef?.sumberData == DataTagSourceKind.list;
  bool get isDerived => tagDef?.sumberData == DataTagSourceKind.derived;

  /// Field ini otomatis terisi/tersedia dari Database Tag (bukan isian
  /// bebas manual).
  bool get isAutoFilled {
    final def = tagDef;
    if (def == null) return false;
    switch (def.sumberData) {
      case DataTagSourceKind.single:
        return (controller?.text.isNotEmpty ?? false);
      case DataTagSourceKind.list:
      case DataTagSourceKind.derived:
        return true;
    }
  }
}

/// Mengelola sekumpulan field form yang tiap fieldnya bisa punya `kode_tag`
/// mengarah ke [DatabaseTagRepository] — inti dari fitur "form otomatis
/// terlookup lewat kode_tag" (auto-fill teks, dropdown untuk data list,
/// derived field yang ikut pilihan dropdown pasangannya).
///
/// Dipakai oleh `AssetTemplateFormPage` (template SVG bawaan) dan
/// `SavedDesignFormPage` (Custom Template Builder) supaya logikanya tidak
/// dobel.
class TagAwareFormController extends ChangeNotifier {
  TagAwareFormController(this._repo);

  final DatabaseTagRepository _repo;
  final Map<String, TagAwareFieldState> _fields = {};

  DatabaseTagRepository get repo => _repo;

  /// Daftarkan satu field teks/angka. [kodeTag] boleh null/tidak dikenal —
  /// field akan jadi isian bebas biasa.
  void registerField({
    required String formKey,
    required String label,
    String? kodeTag,
  }) {
    final tagDef = _repo.byKodeTag(kodeTag);
    if (tagDef == null) {
      _fields[formKey] = TagAwareFieldState(
        formKey: formKey,
        label: label,
        controller: TextEditingController(),
      );
      return;
    }

    switch (tagDef.sumberData) {
      case DataTagSourceKind.single:
        final value = _repo.singleValue(tagDef.kodeTag) ?? '';
        _fields[formKey] = TagAwareFieldState(
          formKey: formKey,
          label: label,
          tagDef: tagDef,
          controller: TextEditingController(text: value),
        );
        break;
      case DataTagSourceKind.list:
        _fields[formKey] = TagAwareFieldState(
          formKey: formKey,
          label: label,
          tagDef: tagDef,
          dropdownValue: _repo.defaultSelectedValue(tagDef.kodeTag),
        );
        break;
      case DataTagSourceKind.derived:
        _fields[formKey] = TagAwareFieldState(
          formKey: formKey,
          label: label,
          tagDef: tagDef,
          controller: TextEditingController(),
        );
        break;
    }
  }

  /// Panggil sekali setelah semua field terdaftar, supaya field `derived`
  /// punya nilai awal berdasarkan default pilihan dropdown pasangannya.
  void resolveInitialValues() {
    for (final field in _fields.values) {
      _recomputeDerived(field);
    }
  }

  TagAwareFieldState field(String formKey) => _fields[formKey]!;

  List<Map<String, dynamic>> dropdownRows(TagAwareFieldState field) {
    final sourceRef = field.tagDef?.sourceRef;
    if (sourceRef == null) return const [];
    return _repo.listRows(sourceRef);
  }

  void onDropdownChanged(String formKey, String value) {
    final target = _fields[formKey];
    if (target == null) return;
    target.dropdownValue = value;

    for (final other in _fields.values) {
      if (other.isDerived && other.tagDef?.dependsOn == target.tagDef?.kodeTag) {
        _recomputeDerived(other);
      }
    }
    notifyListeners();
  }

  void _recomputeDerived(TagAwareFieldState field) {
    final tagDef = field.tagDef;
    if (tagDef == null || tagDef.sumberData != DataTagSourceKind.derived) {
      return;
    }
    TagAwareFieldState? dependency;
    for (final other in _fields.values) {
      if (other.tagDef?.kodeTag == tagDef.dependsOn) {
        dependency = other;
        break;
      }
    }
    final selected = dependency?.dropdownValue;
    field.controller?.text = _repo.derivedValue(tagDef, selected) ?? '';
  }

  /// Kumpulkan nilai akhir semua field (formKey asli -> nilai string),
  /// dipakai untuk substitusi placeholder SVG persis seperti sebelumnya.
  Map<String, String> collectValues() {
    final values = <String, String>{};
    for (final field in _fields.values) {
      if (field.isDropdown) {
        final tagDef = field.tagDef!;
        final rows = dropdownRows(field);
        Map<String, dynamic>? matched;
        for (final row in rows) {
          if (row[tagDef.valueField]?.toString() == field.dropdownValue) {
            matched = row;
            break;
          }
        }
        values[field.formKey] =
            matched?[tagDef.labelField]?.toString() ?? '';
      } else {
        values[field.formKey] = field.controller?.text.trim() ?? '';
      }
    }
    return values;
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.controller?.dispose();
    }
    super.dispose();
  }
}
