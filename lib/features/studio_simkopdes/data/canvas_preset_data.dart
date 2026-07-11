import '../models/canvas_preset.dart';

/// Preset kanvas awal. Posisi elemen bebas (bukan grid) — preset di sini
/// murni soal rasio editor + resolusi output.
class CanvasPresetData {
  const CanvasPresetData._();

  static const List<CanvasPreset> presets = [
    CanvasPreset(
      id: 'poster',
      name: 'Poster',
      aspectRatio: 2480 / 3508,
      outputWidth: 2480,
      outputHeight: 3508,
    ),
    CanvasPreset(
      id: 'sertifikat',
      name: 'Sertifikat',
      aspectRatio: 3508 / 2480,
      outputWidth: 3508,
      outputHeight: 2480,
    ),
    CanvasPreset(
      id: 'label',
      name: 'Label',
      aspectRatio: 1,
      outputWidth: 1080,
      outputHeight: 1080,
    ),
    CanvasPreset(
      id: 'ig_feed_4_5',
      name: 'IG Feed 4:5',
      aspectRatio: 1080 / 1350,
      outputWidth: 1080,
      outputHeight: 1350,
    ),
    CanvasPreset(
      id: 'ig_story_9_16',
      name: 'IG Story 9:16',
      aspectRatio: 1080 / 1920,
      outputWidth: 1080,
      outputHeight: 1920,
    ),
    CanvasPreset(
      id: 'wa_poster',
      name: 'WA Poster',
      aspectRatio: 1080 / 1350,
      outputWidth: 1080,
      outputHeight: 1350,
    ),
    CanvasPreset(
      id: 'banner_landscape',
      name: 'Banner Landscape',
      aspectRatio: 1920 / 640,
      outputWidth: 1920,
      outputHeight: 640,
    ),
  ];

  static CanvasPreset byId(String id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => presets.first);
}
