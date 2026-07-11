import 'package:share_plus/share_plus.dart';

import '../models/generated_output.dart';

/// Service untuk membagikan file hasil export menggunakan share_plus.
///
/// Karena file sudah tersimpan lokal, kita cukup mengirim path-nya ke sheet
/// share bawaan OS (WhatsApp, Email, Drive, dll.).
class LocalShareService {
  const LocalShareService();

  Future<void> shareOutput(GeneratedOutput output) async {
    final params = ShareParams(
      text: 'Dibuat dengan Karya by Simkopdes — ${output.templateName}',
      files: [XFile(output.filePath)],
    );
    await SharePlus.instance.share(params);
  }

  /// Bagikan banyak file hasil "Blasting" (bulk generate) sekaligus lewat
  /// satu sheet share OS.
  Future<void> shareOutputs(List<GeneratedOutput> outputs) async {
    if (outputs.isEmpty) return;
    final params = ShareParams(
      text: 'Dibuat dengan Karya by Simkopdes — ${outputs.length} file',
      files: [for (final o in outputs) XFile(o.filePath)],
    );
    await SharePlus.instance.share(params);
  }
}
