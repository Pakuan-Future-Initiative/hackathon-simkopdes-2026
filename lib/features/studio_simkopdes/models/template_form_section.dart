/// Pengelompokan field pada form (dari metadata JSON `form_sections`).
///
/// Opsional — kalau template tidak mendeklarasikannya, form cukup
/// menampilkan semua field dalam satu grup datar.
class TemplateFormSection {
  final String title;
  final List<String> fieldKeys;

  const TemplateFormSection({required this.title, required this.fieldKeys});

  factory TemplateFormSection.fromJson(Map<String, dynamic> json) {
    return TemplateFormSection(
      title: json['title'] as String,
      fieldKeys: (json['fields'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }
}
