/// Format file hasil export.
enum OutputFormat {
  png('PNG', 'png'),
  jpg('JPG', 'jpg'),
  pdf('PDF', 'pdf');

  const OutputFormat(this.label, this.extension);

  final String label;
  final String extension;
}

/// Hasil generate lokal. Menyimpan lokasi file di HP (bukan di server).
class GeneratedOutput {
  final String filePath;
  final String fileName;
  final OutputFormat format;
  final String templateName;
  final DateTime createdAt;

  const GeneratedOutput({
    required this.filePath,
    required this.fileName,
    required this.format,
    required this.templateName,
    required this.createdAt,
  });
}
