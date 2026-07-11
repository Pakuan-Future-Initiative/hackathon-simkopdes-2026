/// Tipe input yang dirender untuk sebuah [DataTagField].
enum DataTagInputType { text, number, dropdown }

DataTagInputType _inputTypeFromJson(String? raw) {
  switch (raw) {
    case 'number':
      return DataTagInputType.number;
    case 'dropdown':
      return DataTagInputType.dropdown;
    default:
      return DataTagInputType.text;
  }
}

/// Asal nilai sebuah [DataTagField].
///
/// - `single`: satu nilai tetap di `data.single[kode_tag]`.
/// - `list`: banyak baris di `data[source_ref]`, user memilih salah satu
///   (dropdown) berdasarkan [labelField]/[valueField].
/// - `derived`: nilai turunan yang ikut baris terpilih dari tag lain
///   ([dependsOn]) — dicari di `data[sourceRef]` lewat [lookupKey], nilai
///   yang ditampilkan adalah [displayField].
enum DataTagSourceKind { single, list, derived }

DataTagSourceKind _sourceKindFromJson(String? raw) {
  switch (raw) {
    case 'list':
      return DataTagSourceKind.list;
    case 'derived':
      return DataTagSourceKind.derived;
    default:
      return DataTagSourceKind.single;
  }
}

/// Satu definisi field dari `schema` di `assets/data/databasetag.json`.
///
/// Ini adalah "registry" kode_tag terpusat: `TemplateFieldDef.tag` (template
/// SVG bawaan) dan `TemplateElement.fieldKey` (Custom Template Builder)
/// dicocokkan ke [kodeTag] di sini lewat `DatabaseTagRepository.byKodeTag`.
/// Kode_tag yang tidak ditemukan di registry ini otomatis berarti "isian
/// bebas" bagi pemanggil.
class DataTagField {
  final String label;
  final String kodeTag;
  final DataTagInputType tipeInput;
  final DataTagSourceKind sumberData;
  final String? sourceRef;
  final String? labelField;
  final String? valueField;
  final String? dependsOn;
  final String? lookupKey;
  final String? displayField;
  final bool readonly;

  const DataTagField({
    required this.label,
    required this.kodeTag,
    required this.tipeInput,
    required this.sumberData,
    this.sourceRef,
    this.labelField,
    this.valueField,
    this.dependsOn,
    this.lookupKey,
    this.displayField,
    this.readonly = false,
  });

  factory DataTagField.fromJson(Map<String, dynamic> json) => DataTagField(
        label: json['label'] as String,
        kodeTag: json['kode_tag'] as String,
        tipeInput: _inputTypeFromJson(json['tipe_input'] as String?),
        sumberData: _sourceKindFromJson(json['sumber_data'] as String?),
        sourceRef: json['source_ref'] as String?,
        labelField: json['label_field'] as String?,
        valueField: json['value_field'] as String?,
        dependsOn: json['depends_on'] as String?,
        lookupKey: json['lookup_key'] as String?,
        displayField: json['display_field'] as String?,
        readonly: json['readonly'] as bool? ?? false,
      );
}
