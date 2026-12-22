class ExportPreset {
  const ExportPreset({
    required this.id,
    required this.label,
    required this.width,
    required this.height,
    this.isCustom = false,
  });

  final String id;
  final String label;
  final int width;
  final int height;
  final bool isCustom;

  String get subtitle => isCustom ? 'Auto-detected screen' : '$width × $height px';
}

const List<ExportPreset> kExportPresets = [
  ExportPreset(
    id: 'universal_9_16',
    label: 'Universal 9:16',
    width: 1080,
    height: 1920,
  ),
  ExportPreset(
    id: 'oneplus_11r',
    label: 'OnePlus 11R / 20.1:9',
    width: 1240,
    height: 2772,
  ),
  ExportPreset(
    id: 'android_qhd',
    label: 'High-End Android 9:20',
    width: 1440,
    height: 3120,
  ),
  ExportPreset(
    id: 'iphone_pro_max',
    label: 'iPhone Pro Max 9:19.5',
    width: 1290,
    height: 2796,
  ),
  ExportPreset(
    id: 'custom_screen',
    label: 'Custom Screen',
    width: 1080,
    height: 2400,
    isCustom: true,
  ),
];

const double kDefaultTopSafeZoneRatio = 0.24;
const double kDefaultBottomSafeZoneRatio = 0.12;
const String kWallpaperChannelName = 'com.markday.app/wallpaper';
const int kCurrentSchemaVersion = 1;
