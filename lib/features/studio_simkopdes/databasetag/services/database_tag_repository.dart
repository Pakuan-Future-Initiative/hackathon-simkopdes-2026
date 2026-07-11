import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/data_tag_field.dart';

/// Sumber data terpusat ("Database Tag") dari `assets/data/databasetag.json`.
///
/// Satu file ini menggantikan seluruh data koperasi/anggota/produk yang
/// tadinya tersebar (mart SQLite, mock hardcoded, dst). Dipakai untuk:
/// - Lookup profil pengguna ([singleValue]).
/// - Auto-fill/dropdown form generate template lewat kode_tag ([byKodeTag],
///   [listRows], [derivedValue]) — lihat `TagAwareFormController`.
///
/// Kode_tag yang tidak terdaftar di [schema] bukan error: pemanggil cukup
/// memperlakukannya sebagai isian bebas (lihat pemakaian di
/// `TagAwareFormField`).
class DatabaseTagRepository {
  DatabaseTagRepository._();

  static final DatabaseTagRepository instance = DatabaseTagRepository._();

  static const String _assetPath = 'assets/data/databasetag.json';

  List<DataTagField>? _schema;
  Map<String, dynamic>? _single;
  Map<String, List<Map<String, dynamic>>>? _lists;
  Map<String, String>? _selectedValues;

  Future<void> ensureLoaded() async {
    if (_schema != null) return;

    final raw = await rootBundle.loadString(_assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;

    _schema = (json['schema'] as List)
        .cast<Map<String, dynamic>>()
        .map(DataTagField.fromJson)
        .toList();

    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    _single = (data['single'] as Map<String, dynamic>?) ?? const {};
    _lists = {
      for (final entry in data.entries)
        if (entry.key != 'single')
          entry.key: (entry.value as List).cast<Map<String, dynamic>>(),
    };

    final selected =
        (json['selected_values'] as Map<String, dynamic>?) ?? const {};
    _selectedValues = selected.map((k, v) => MapEntry(k, v.toString()));
  }

  List<DataTagField> get schema => List.unmodifiable(_schema ?? const []);

  DataTagField? byKodeTag(String? kodeTag) {
    if (kodeTag == null || kodeTag.isEmpty) return null;
    for (final field in _schema ?? const <DataTagField>[]) {
      if (field.kodeTag == kodeTag) return field;
    }
    return null;
  }

  /// Nilai tunggal untuk kode_tag `sumber_data == single`, atau null bila
  /// tidak ada.
  String? singleValue(String kodeTag) {
    final value = (_single ?? const {})[kodeTag];
    return value?.toString();
  }

  /// Baris data mentah untuk sebuah `source_ref` (mis. `anggota`, `produk`).
  List<Map<String, dynamic>> listRows(String sourceRef) =>
      (_lists ?? const {})[sourceRef] ?? const [];

  /// Nilai turunan (`sumber_data == derived`): cari baris di
  /// `data[field.sourceRef]` yang `field.lookupKey`-nya == [selectedValue],
  /// lalu kembalikan `field.displayField`-nya.
  String? derivedValue(DataTagField field, String? selectedValue) {
    if (selectedValue == null || selectedValue.isEmpty) return null;
    final sourceRef = field.sourceRef;
    final lookupKey = field.lookupKey;
    final displayField = field.displayField;
    if (sourceRef == null || lookupKey == null || displayField == null) {
      return null;
    }
    for (final row in listRows(sourceRef)) {
      if (row[lookupKey]?.toString() == selectedValue) {
        return row[displayField]?.toString();
      }
    }
    return null;
  }

  /// Nilai default terpilih (`selected_values` di JSON) untuk kode_tag
  /// dropdown, dipakai supaya form generate langsung punya pilihan awal.
  String? defaultSelectedValue(String kodeTag) =>
      (_selectedValues ?? const {})[kodeTag];
}
