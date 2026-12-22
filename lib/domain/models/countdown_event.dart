import 'dart:convert';
import '../../core/constants/export_presets.dart';
import '../../core/theme/markday_themes.dart';

class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.offsetDays,
    this.iconKey = 'check',
    this.isCompleted = false,
    this.notes = '',
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final int offsetDays;
  final String iconKey;
  final bool isCompleted;
  final String notes;
  final int sortOrder;

  Milestone copyWith({
    String? id,
    String? title,
    int? offsetDays,
    String? iconKey,
    bool? isCompleted,
    String? notes,
    int? sortOrder,
  }) {
    return Milestone(
      id: id ?? this.id,
      title: title ?? this.title,
      offsetDays: offsetDays ?? this.offsetDays,
      iconKey: iconKey ?? this.iconKey,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'offsetDays': offsetDays,
        'iconKey': iconKey,
        'isCompleted': isCompleted,
        'notes': notes,
        'sortOrder': sortOrder,
      };

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Milestone',
      offsetDays: (json['offsetDays'] as num?)?.toInt() ?? 0,
      iconKey: json['iconKey'] as String? ?? 'check',
      isCompleted: json['isCompleted'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}

class LayoutConfig {
  const LayoutConfig({
    this.cardStyle = 'single_glass',
    this.topSafeZoneRatio = kDefaultTopSafeZoneRatio,
    this.bottomSafeZoneRatio = kDefaultBottomSafeZoneRatio,
    this.horizontalPaddingPx = 24,
    this.cardRadiusPx = 24,
    this.glassBlurSigma = 18,
    this.glassOpacity = 0.16,
    this.photoDimOpacity = 0.35,
    this.photoBlurSigma = 0.0,
    this.fontPairingId = 'editorial_serif_sans',
    this.density = 'comfortable',
    this.completedBehavior = 'dim',
    this.showIcons = true,
    this.showDates = true,
    this.showProgressBar = true,
    this.showHeader = true,
    this.titleScale = 1.0,
    this.milestoneScale = 1.0,
  });

  final String cardStyle;
  final double topSafeZoneRatio;
  final double bottomSafeZoneRatio;
  final double horizontalPaddingPx;
  final double cardRadiusPx;
  final double glassBlurSigma;
  final double glassOpacity;
  final double photoDimOpacity;
  final double photoBlurSigma;
  final String fontPairingId;
  final String density;
  final String completedBehavior;
  final bool showIcons;
  final bool showDates;
  final bool showProgressBar;
  final bool showHeader;
  final double titleScale;
  final double milestoneScale;

  LayoutConfig copyWith({
    String? cardStyle,
    double? topSafeZoneRatio,
    double? bottomSafeZoneRatio,
    double? horizontalPaddingPx,
    double? cardRadiusPx,
    double? glassBlurSigma,
    double? glassOpacity,
    double? photoDimOpacity,
    double? photoBlurSigma,
    String? fontPairingId,
    String? density,
    String? completedBehavior,
    bool? showIcons,
    bool? showDates,
    bool? showProgressBar,
    bool? showHeader,
    double? titleScale,
    double? milestoneScale,
  }) {
    return LayoutConfig(
      cardStyle: cardStyle ?? this.cardStyle,
      topSafeZoneRatio: topSafeZoneRatio ?? this.topSafeZoneRatio,
      bottomSafeZoneRatio: bottomSafeZoneRatio ?? this.bottomSafeZoneRatio,
      horizontalPaddingPx: horizontalPaddingPx ?? this.horizontalPaddingPx,
      cardRadiusPx: cardRadiusPx ?? this.cardRadiusPx,
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      photoDimOpacity: photoDimOpacity ?? this.photoDimOpacity,
      photoBlurSigma: photoBlurSigma ?? this.photoBlurSigma,
      fontPairingId: fontPairingId ?? this.fontPairingId,
      density: density ?? this.density,
      completedBehavior: completedBehavior ?? this.completedBehavior,
      showIcons: showIcons ?? this.showIcons,
      showDates: showDates ?? this.showDates,
      showProgressBar: showProgressBar ?? this.showProgressBar,
      showHeader: showHeader ?? this.showHeader,
      titleScale: titleScale ?? this.titleScale,
      milestoneScale: milestoneScale ?? this.milestoneScale,
    );
  }

  Map<String, dynamic> toJson() => {
        'cardStyle': cardStyle,
        'topSafeZoneRatio': topSafeZoneRatio,
        'bottomSafeZoneRatio': bottomSafeZoneRatio,
        'horizontalPaddingPx': horizontalPaddingPx,
        'cardRadiusPx': cardRadiusPx,
        'glassBlurSigma': glassBlurSigma,
        'glassOpacity': glassOpacity,
        'photoDimOpacity': photoDimOpacity,
        'photoBlurSigma': photoBlurSigma,
        'fontPairingId': fontPairingId,
        'density': density,
        'completedBehavior': completedBehavior,
        'showIcons': showIcons,
        'showDates': showDates,
        'showProgressBar': showProgressBar,
        'showHeader': showHeader,
        'titleScale': titleScale,
        'milestoneScale': milestoneScale,
      };

  factory LayoutConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LayoutConfig();
    return LayoutConfig(
      cardStyle: json['cardStyle'] as String? ?? 'single_glass',
      topSafeZoneRatio: (json['topSafeZoneRatio'] as num?)?.toDouble() ?? kDefaultTopSafeZoneRatio,
      bottomSafeZoneRatio: (json['bottomSafeZoneRatio'] as num?)?.toDouble() ?? kDefaultBottomSafeZoneRatio,
      horizontalPaddingPx: (json['horizontalPaddingPx'] as num?)?.toDouble() ?? 24,
      cardRadiusPx: (json['cardRadiusPx'] as num?)?.toDouble() ?? 24,
      glassBlurSigma: (json['glassBlurSigma'] as num?)?.toDouble() ?? 18,
      glassOpacity: (json['glassOpacity'] as num?)?.toDouble() ?? 0.16,
      photoDimOpacity: (json['photoDimOpacity'] as num?)?.toDouble() ?? 0.35,
      photoBlurSigma: (json['photoBlurSigma'] as num?)?.toDouble() ?? 0.0,
      fontPairingId: json['fontPairingId'] as String? ?? 'editorial_serif_sans',
      density: json['density'] as String? ?? 'comfortable',
      completedBehavior: json['completedBehavior'] as String? ?? 'dim',
      showIcons: json['showIcons'] as bool? ?? true,
      showDates: json['showDates'] as bool? ?? true,
      showProgressBar: json['showProgressBar'] as bool? ?? true,
      showHeader: json['showHeader'] as bool? ?? true,
      titleScale: (json['titleScale'] as num?)?.toDouble() ?? 1.0,
      milestoneScale: (json['milestoneScale'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class ParticleConfig {
  const ParticleConfig({
    this.style = 'embers',
    this.density = 0.55,
    this.speed = 0.45,
    this.includeStaticInExport = true,
  });

  final String style;
  final double density;
  final double speed;
  final bool includeStaticInExport;

  ParticleConfig copyWith({
    String? style,
    double? density,
    double? speed,
    bool? includeStaticInExport,
  }) {
    return ParticleConfig(
      style: style ?? this.style,
      density: density ?? this.density,
      speed: speed ?? this.speed,
      includeStaticInExport: includeStaticInExport ?? this.includeStaticInExport,
    );
  }

  Map<String, dynamic> toJson() => {
        'style': style,
        'density': density,
        'speed': speed,
        'includeStaticInExport': includeStaticInExport,
      };

  factory ParticleConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ParticleConfig();
    return ParticleConfig(
      style: json['style'] as String? ?? 'embers',
      density: (json['density'] as num?)?.toDouble() ?? 0.55,
      speed: (json['speed'] as num?)?.toDouble() ?? 0.45,
      includeStaticInExport: json['includeStaticInExport'] as bool? ?? true,
    );
  }
}

class ReminderConfig {
  const ReminderConfig({
    this.dailyEnabled = false,
    this.dailyHour = 20,
    this.dailyMinute = 0,
    this.milestoneMorningAlerts = false,
    this.autoRefreshWallpaperAndroid = false,
  });

  final bool dailyEnabled;
  final int dailyHour;
  final int dailyMinute;
  final bool milestoneMorningAlerts;
  final bool autoRefreshWallpaperAndroid;

  ReminderConfig copyWith({
    bool? dailyEnabled,
    int? dailyHour,
    int? dailyMinute,
    bool? milestoneMorningAlerts,
    bool? autoRefreshWallpaperAndroid,
  }) {
    return ReminderConfig(
      dailyEnabled: dailyEnabled ?? this.dailyEnabled,
      dailyHour: dailyHour ?? this.dailyHour,
      dailyMinute: dailyMinute ?? this.dailyMinute,
      milestoneMorningAlerts: milestoneMorningAlerts ?? this.milestoneMorningAlerts,
      autoRefreshWallpaperAndroid: autoRefreshWallpaperAndroid ?? this.autoRefreshWallpaperAndroid,
    );
  }

  Map<String, dynamic> toJson() => {
        'dailyEnabled': dailyEnabled,
        'dailyHour': dailyHour,
        'dailyMinute': dailyMinute,
        'milestoneMorningAlerts': milestoneMorningAlerts,
        'autoRefreshWallpaperAndroid': autoRefreshWallpaperAndroid,
      };

  factory ReminderConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ReminderConfig();
    return ReminderConfig(
      dailyEnabled: json['dailyEnabled'] as bool? ?? false,
      dailyHour: (json['dailyHour'] as num?)?.toInt() ?? 20,
      dailyMinute: (json['dailyMinute'] as num?)?.toInt() ?? 0,
      milestoneMorningAlerts: json['milestoneMorningAlerts'] as bool? ?? false,
      autoRefreshWallpaperAndroid: json['autoRefreshWallpaperAndroid'] as bool? ?? false,
    );
  }
}

class CountdownEvent {
  const CountdownEvent({
    this.schemaVersion = kCurrentSchemaVersion,
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.targetDate,
    this.displayFormat = 't_minus',
    this.footerText = '',
    this.themeId = 'friendsgiving_glow',
    this.customPhotoPath,
    this.customGradientHex,
    this.customAccentHex,
    this.layout = const LayoutConfig(),
    this.particles = const ParticleConfig(),
    this.reminders = const ReminderConfig(),
    this.milestones = const [],
    this.isArchived = false,
  });

  final int schemaVersion;
  final String id;
  final String title;
  final String subtitle;
  final DateTime targetDate;
  final String displayFormat;
  final String footerText;
  final String themeId;
  final String? customPhotoPath;
  final List<String>? customGradientHex;
  final String? customAccentHex;
  final LayoutConfig layout;
  final ParticleConfig particles;
  final ReminderConfig reminders;
  final List<Milestone> milestones;
  final bool isArchived;

  MarkDayThemePalette get palette => resolveThemePalette(themeId);

  List<String> get effectiveGradientHex =>
      (customGradientHex != null && customGradientHex!.length >= 2)
          ? customGradientHex!
          : palette.gradientHex;

  int get completedCount => milestones.where((m) => m.isCompleted).length;

  double get progress =>
      milestones.isEmpty ? 0.0 : completedCount / milestones.length;

  CountdownEvent copyWith({
    int? schemaVersion,
    String? id,
    String? title,
    String? subtitle,
    DateTime? targetDate,
    String? displayFormat,
    String? footerText,
    String? themeId,
    String? customPhotoPath,
    bool clearCustomPhoto = false,
    List<String>? customGradientHex,
    bool clearCustomGradient = false,
    String? customAccentHex,
    LayoutConfig? layout,
    ParticleConfig? particles,
    ReminderConfig? reminders,
    List<Milestone>? milestones,
    bool? isArchived,
  }) {
    return CountdownEvent(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      targetDate: targetDate ?? this.targetDate,
      displayFormat: displayFormat ?? this.displayFormat,
      footerText: footerText ?? this.footerText,
      themeId: themeId ?? this.themeId,
      customPhotoPath: clearCustomPhoto ? null : (customPhotoPath ?? this.customPhotoPath),
      customGradientHex: clearCustomGradient ? null : (customGradientHex ?? this.customGradientHex),
      customAccentHex: customAccentHex ?? this.customAccentHex,
      layout: layout ?? this.layout,
      particles: particles ?? this.particles,
      reminders: reminders ?? this.reminders,
      milestones: milestones ?? this.milestones,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'targetDateIso': targetDate.toIso8601String(),
        'displayFormat': displayFormat,
        'footerText': footerText,
        'themeId': themeId,
        'customPhotoPath': customPhotoPath,
        'customGradientHex': effectiveGradientHex,
        'customAccentHex': customAccentHex,
        'layout': layout.toJson(),
        'particles': particles.toJson(),
        'reminders': reminders.toJson(),
        'milestones': milestones.map((m) => m.toJson()).toList(),
        'isArchived': isArchived,
      };

  factory CountdownEvent.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final targetIso = json['targetDateIso'];
    if (id is! String || id.isEmpty || title is! String || targetIso is! String) {
      throw const FormatException('Invalid CountdownEvent JSON: missing required id, title, or targetDateIso.');
    }
    final parsedDate = DateTime.tryParse(targetIso);
    if (parsedDate == null) {
      throw FormatException('Invalid targetDateIso: $targetIso');
    }

    final rawMilestones = json['milestones'];
    final milestones = <Milestone>[];
    if (rawMilestones is List) {
      for (final item in rawMilestones) {
        if (item is Map<String, dynamic>) {
          milestones.add(Milestone.fromJson(item));
        }
      }
    }

    final rawGrad = json['customGradientHex'];
    List<String>? gradientHex;
    if (rawGrad is List) {
      gradientHex = rawGrad.whereType<String>().toList();
    }

    return CountdownEvent(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? kCurrentSchemaVersion,
      id: id,
      title: title,
      subtitle: json['subtitle'] as String? ?? '',
      targetDate: parsedDate,
      displayFormat: json['displayFormat'] as String? ?? 't_minus',
      footerText: json['footerText'] as String? ?? '',
      themeId: json['themeId'] as String? ?? 'friendsgiving_glow',
      customPhotoPath: json['customPhotoPath'] as String?,
      customGradientHex: gradientHex,
      customAccentHex: json['customAccentHex'] as String?,
      layout: LayoutConfig.fromJson(json['layout'] as Map<String, dynamic>?),
      particles: ParticleConfig.fromJson(json['particles'] as Map<String, dynamic>?),
      reminders: ReminderConfig.fromJson(json['reminders'] as Map<String, dynamic>?),
      milestones: milestones,
      isArchived: json['isArchived'] as bool? ?? false,
    );
  }

  String toJsonString() => jsonEncode(toJson());
}
