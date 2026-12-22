import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:intl/intl.dart';

import '../core/constants/icon_registry.dart';
import '../core/theme/markday_themes.dart';
import '../core/utils/t_minus_calculator.dart';
import '../domain/models/countdown_event.dart';

/// Pure Dart `ui.PictureRecorder` + `ui.Canvas` wallpaper renderer.
///
/// Works identically inside the Studio AND inside a headless Android
/// `workmanager` background isolate where no widget tree is mounted.
class WallpaperRenderer {
  const WallpaperRenderer._();

  static Future<Uint8List> renderToPngBytes(
    CountdownEvent event, {
    required int width,
    required int height,
    DateTime? now,
    bool includeParticles = true,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
    final size = Size(width.toDouble(), height.toDouble());

    ui.Image? customImage;
    if (event.customPhotoPath != null && event.customPhotoPath!.isNotEmpty) {
      final file = File(event.customPhotoPath!);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        customImage = frame.image;
      }
    }

    paintWallpaper(
      canvas: canvas,
      size: size,
      event: event,
      now: now,
      customPhoto: customImage,
      includeParticles: includeParticles && event.particles.includeStaticInExport,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    customImage?.dispose();
    image.dispose();
    picture.dispose();

    if (byteData == null) {
      throw StateError('Failed to encode wallpaper image to PNG bytes.');
    }
    return byteData.buffer.asUint8List();
  }

  static void paintWallpaper({
    required ui.Canvas canvas,
    required Size size,
    required CountdownEvent event,
    DateTime? now,
    ui.Image? customPhoto,
    bool includeParticles = true,
  }) {
    final palette = event.palette;
    final accent = event.customAccentHex != null
        ? colorFromHex(event.customAccentHex!, fallback: palette.accent)
        : palette.accent;
    final gradientColors = event.effectiveGradientHex
        .map((hex) => colorFromHex(hex, fallback: palette.gradientColors.first))
        .toList();
    if (gradientColors.length < 2) {
      gradientColors.addAll(palette.gradientColors);
    }

    final rect = Offset.zero & size;
    final scale = size.width / 1080.0;

    // 1. Background gradient
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(size.width * 0.35, size.height),
        gradientColors,
        List<double>.generate(
          gradientColors.length,
          (i) => i / (gradientColors.length - 1),
        ),
      );
    canvas.drawRect(rect, bgPaint);

    // 2. Optional custom photo background with cover fit + dim scrim
    if (customPhoto != null) {
      final srcSize = Size(customPhoto.width.toDouble(), customPhoto.height.toDouble());
      final fitted = applyBoxFit(BoxFit.cover, srcSize, size);
      final srcRect = Alignment.center.inscribe(fitted.source, Offset.zero & srcSize);
      final dstRect = Alignment.center.inscribe(fitted.destination, rect);
      final photoPaint = Paint()..filterQuality = FilterQuality.high;
      if (event.layout.photoBlurSigma > 0.2) {
        photoPaint.imageFilter = ui.ImageFilter.blur(
          sigmaX: event.layout.photoBlurSigma * scale,
          sigmaY: event.layout.photoBlurSigma * scale,
        );
      }
      canvas.drawImageRect(customPhoto, srcRect, dstRect, photoPaint);

      final scrimPaint = Paint()
        ..color = Color.fromRGBO(0, 0, 0, event.layout.photoDimOpacity.clamp(0.0, 0.85));
      canvas.drawRect(rect, scrimPaint);
    }

    // 3. Soft atmospheric radial glows for depth
    final glowTop = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.82, size.height * 0.16),
        size.width * 0.65,
        [accent.withValues(alpha: 0.26), accent.withValues(alpha: 0.0)],
      );
    canvas.drawRect(rect, glowTop);

    final glowBottom = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.15, size.height * 0.82),
        size.width * 0.72,
        [
          (palette.secondaryAccent ?? gradientColors.last).withValues(alpha: 0.20),
          const Color(0x00000000),
        ],
      );
    canvas.drawRect(rect, glowBottom);

    // 4. Optional static ambient particles
    if (includeParticles && event.particles.style != 'none') {
      _paintStaticParticles(
        canvas: canvas,
        size: size,
        style: event.particles.style,
        density: event.particles.density,
        color: palette.particleColor,
        seed: event.id.hashCode,
      );
    }

    // 5. Safe-zone bounded content layout
    final topOffset = size.height * event.layout.topSafeZoneRatio.clamp(0.10, 0.42);
    final bottomOffset = size.height * event.layout.bottomSafeZoneRatio.clamp(0.06, 0.24);
    final padX = (event.layout.horizontalPaddingPx * 2.2 * scale).clamp(24.0, size.width * 0.14);
    final contentWidth = size.width - padX * 2;
    final maxY = size.height - bottomOffset;

    double cursorY = topOffset;
    final daysRemaining = TMinusCalculator.daysRemaining(event.targetDate, now: now);

    // 6. Optional hero header
    if (event.layout.showHeader) {
      cursorY = _paintHeader(
        canvas: canvas,
        left: padX,
        top: cursorY,
        width: contentWidth,
        scale: scale,
        event: event,
        daysRemaining: daysRemaining,
        palette: palette,
        accent: accent,
      );
      cursorY += 34 * scale;
    }

    // 7. Milestone list
    final visibleMilestones = _orderMilestones(event);
    final availableHeight = math.max(120.0, maxY - cursorY - (event.footerText.isNotEmpty ? 76 * scale : 16 * scale));
    final rowCount = math.max(1, visibleMilestones.length);
    final densityFactor = switch (event.layout.density) {
      'compact' => 0.86,
      'spacious' => 1.14,
      _ => 1.0,
    };
    final cardPad = 28 * scale;
    final idealRowH = (96 * scale) * densityFactor;
    final gap = 14 * scale;
    final maxRowH = (availableHeight - cardPad * 2 - gap * (rowCount - 1)) / rowCount;
    final rowH = math.min(idealRowH, math.max(54 * scale, maxRowH));
    final radius = event.layout.cardRadiusPx * 2.0 * scale;

    if (event.layout.cardStyle == 'floating_pills') {
      for (final m in visibleMilestones) {
        if (cursorY + rowH > maxY) break;
        final pillRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(padX, cursorY, contentWidth, rowH),
          Radius.circular(radius * 0.85),
        );
        _drawGlassSurface(canvas, pillRect, palette, event.layout.glassOpacity, scale);
        _paintMilestoneRow(
          canvas: canvas,
          rect: pillRect.outerRect.deflate(14 * scale),
          milestone: m,
          targetDate: event.targetDate,
          daysRemaining: daysRemaining,
          event: event,
          palette: palette,
          accent: accent,
          scale: scale,
        );
        cursorY += rowH + gap;
      }
    } else {
      final totalCardH = math.min(
        availableHeight,
        cardPad * 2 + rowCount * rowH + (rowCount - 1) * gap,
      );
      final cardRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(padX, cursorY, contentWidth, totalCardH),
        Radius.circular(radius),
      );
      _drawGlassSurface(canvas, cardRect, palette, event.layout.glassOpacity, scale);

      double innerY = cursorY + cardPad;
      for (var i = 0; i < visibleMilestones.length; i++) {
        if (innerY + rowH > cursorY + totalCardH - 8 * scale) break;
        _paintMilestoneRow(
          canvas: canvas,
          rect: Rect.fromLTWH(padX + cardPad * 0.85, innerY, contentWidth - cardPad * 1.7, rowH),
          milestone: visibleMilestones[i],
          targetDate: event.targetDate,
          daysRemaining: daysRemaining,
          event: event,
          palette: palette,
          accent: accent,
          scale: scale,
        );
        if (i < visibleMilestones.length - 1) {
          final dividerY = innerY + rowH + gap * 0.5;
          canvas.drawLine(
            Offset(padX + cardPad * 0.85, dividerY),
            Offset(padX + contentWidth - cardPad * 0.85, dividerY),
            Paint()
              ..color = palette.glassBorder.withValues(alpha: 0.25)
              ..strokeWidth = math.max(1.0, 1.5 * scale),
          );
        }
        innerY += rowH + gap;
      }
      cursorY += totalCardH + 26 * scale;
    }

    // 8. Optional footer text
    if (event.footerText.trim().isNotEmpty && cursorY + 40 * scale < maxY + bottomOffset * 0.3) {
      final tp = TextPainter(
        text: TextSpan(
          text: event.footerText.trim(),
          style: TextStyle(
            color: palette.secondaryText.withValues(alpha: 0.88),
            fontSize: 28 * scale,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.1 * scale,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: contentWidth);
      tp.paint(canvas, Offset(padX + (contentWidth - tp.width) / 2, cursorY));
    }
  }

  static List<Milestone> _orderMilestones(CountdownEvent event) {
    final copy = [...event.milestones]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return switch (event.layout.completedBehavior) {
      'hide' => copy.where((m) => !m.isCompleted).toList(),
      'move_to_bottom' => [
          ...copy.where((m) => !m.isCompleted),
          ...copy.where((m) => m.isCompleted),
        ],
      _ => copy,
    };
  }

  static double _paintHeader({
    required ui.Canvas canvas,
    required double left,
    required double top,
    required double width,
    required double scale,
    required CountdownEvent event,
    required int daysRemaining,
    required MarkDayThemePalette palette,
    required Color accent,
  }) {
    double y = top;
    final badgeText = TMinusCalculator.formatCountdown(
      daysRemaining,
      displayFormat: event.displayFormat,
    );

    // Big T-minus pill
    final badgePainter = TextPainter(
      text: TextSpan(
        text: badgeText,
        style: TextStyle(
          color: palette.primaryText,
          fontSize: 64 * scale * event.layout.titleScale,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0 * scale,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: width);

    final pillPadX = 32 * scale;
    final pillPadY = 14 * scale;
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        left,
        y,
        math.min(width, badgePainter.width + pillPadX * 2),
        badgePainter.height + pillPadY * 2,
      ),
      Radius.circular(999 * scale),
    );
    _drawGlassSurface(canvas, pillRect, palette, (event.layout.glassOpacity + 0.06).clamp(0.08, 0.65), scale);
    badgePainter.paint(canvas, Offset(left + pillPadX, y + pillPadY));

    // Target date label beside pill
    final dateText = DateFormat('MMM d, yyyy').format(event.targetDate);
    final datePainter = TextPainter(
      text: TextSpan(
        text: dateText.toUpperCase(),
        style: TextStyle(
          color: palette.secondaryText.withValues(alpha: 0.92),
          fontSize: 24 * scale,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.8 * scale,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: width * 0.45);
    datePainter.paint(
      canvas,
      Offset(left + width - datePainter.width, y + (pillRect.height - datePainter.height) / 2),
    );

    y += pillRect.height + 24 * scale;

    // Event title
    final titlePainter = TextPainter(
      text: TextSpan(
        text: event.title,
        style: TextStyle(
          color: palette.primaryText,
          fontSize: 78 * scale * event.layout.titleScale,
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
      maxLines: 2,
      ellipsis: '…',
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: width);
    titlePainter.paint(canvas, Offset(left, y));
    y += titlePainter.height + 10 * scale;

    // Subtitle
    if (event.subtitle.trim().isNotEmpty) {
      final subPainter = TextPainter(
        text: TextSpan(
          text: event.subtitle.trim(),
          style: TextStyle(
            color: palette.secondaryText.withValues(alpha: 0.92),
            fontSize: 32 * scale,
            fontWeight: FontWeight.w500,
          ),
        ),
        maxLines: 1,
        ellipsis: '…',
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: width);
      subPainter.paint(canvas, Offset(left, y));
      y += subPainter.height + 18 * scale;
    }

    // Progress bar
    if (event.layout.showProgressBar && event.milestones.isNotEmpty) {
      final barH = 12 * scale;
      final track = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, y, width, barH),
        Radius.circular(barH),
      );
      canvas.drawRRect(track, Paint()..color = const Color(0x33FFFFFF));

      final fillW = math.max(barH, width * event.progress.clamp(0.0, 1.0));
      final fill = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, y, fillW, barH),
        Radius.circular(barH),
      );
      canvas.drawRRect(fill, Paint()..color = accent);
      y += barH + 10 * scale;
    }

    return y;
  }

  static void _drawGlassSurface(
    ui.Canvas canvas,
    RRect rrect,
    MarkDayThemePalette palette,
    double opacity,
    double scale,
  ) {
    // Soft shadow
    canvas.drawRRect(
      rrect.shift(Offset(0, 10 * scale)),
      Paint()
        ..color = const Color(0x28000000)
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, 22 * scale),
    );

    // Translucent glass fill
    final fillColor = palette.glassTint.withValues(alpha: opacity.clamp(0.06, 0.72));
    canvas.drawRRect(rrect, Paint()..color = fillColor);

    // Specular 1px border
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, 2.0 * scale)
        ..color = palette.glassBorder,
    );
  }

  static void _paintMilestoneRow({
    required ui.Canvas canvas,
    required Rect rect,
    required Milestone milestone,
    required DateTime targetDate,
    required int daysRemaining,
    required CountdownEvent event,
    required MarkDayThemePalette palette,
    required Color accent,
    required double scale,
  }) {
    final isDone = milestone.isCompleted;
    final dimAlpha = (isDone && event.layout.completedBehavior == 'dim') ? 0.56 : 1.0;
    final centerY = rect.center.dy;
    double x = rect.left;

    // Checkbox
    final boxSize = math.min(44 * scale, rect.height * 0.62);
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x + boxSize / 2, centerY), width: boxSize, height: boxSize),
      Radius.circular(boxSize * 0.30),
    );
    if (isDone) {
      canvas.drawRRect(boxRect, Paint()..color = accent);
      final path = Path()
        ..moveTo(boxRect.left + boxSize * 0.25, centerY)
        ..lineTo(boxRect.left + boxSize * 0.44, centerY + boxSize * 0.18)
        ..lineTo(boxRect.left + boxSize * 0.76, centerY - boxSize * 0.19);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF1A1015)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = math.max(2.0, 4.5 * scale),
      );
    } else {
      canvas.drawRRect(
        boxRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, 3.0 * scale)
          ..color = palette.primaryText.withValues(alpha: 0.72),
      );
    }
    x += boxSize + 18 * scale;

    // Category icon glyph chip
    if (event.layout.showIcons) {
      final entry = lookupMilestoneIcon(milestone.iconKey);
      final chipSize = boxSize * 1.05;
      final chipRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x + chipSize / 2, centerY), width: chipSize, height: chipSize),
        Radius.circular(chipSize * 0.32),
      );
      canvas.drawRRect(
        chipRect,
        Paint()..color = const Color(0x24FFFFFF).withValues(alpha: 0.16 * dimAlpha),
      );
      final glyphPainter = TextPainter(
        text: TextSpan(
          text: entry.glyph,
          style: TextStyle(fontSize: chipSize * 0.50),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      glyphPainter.paint(
        canvas,
        Offset(chipRect.center.dx - glyphPainter.width / 2, centerY - glyphPainter.height / 2),
      );
      x += chipSize + 16 * scale;
    }

    // Right side T-XX pill + optional date
    final badgeText = TMinusCalculator.formatMilestoneBadge(milestone.offsetDays);
    final badgePainter = TextPainter(
      text: TextSpan(
        text: badgeText,
        style: TextStyle(
          color: palette.primaryText.withValues(alpha: dimAlpha),
          fontSize: 22 * scale * event.layout.milestoneScale,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    final pillW = badgePainter.width + 24 * scale;
    final pillH = badgePainter.height + 10 * scale;
    final pillRight = rect.right;
    final pillTop = event.layout.showDates ? centerY - pillH + 2 * scale : centerY - pillH / 2;
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pillRight - pillW, pillTop, pillW, pillH),
      Radius.circular(999 * scale),
    );
    canvas.drawRRect(
      pillRect,
      Paint()..color = accent.withValues(alpha: isDone ? 0.28 : 0.36),
    );
    badgePainter.paint(canvas, Offset(pillRect.left + 12 * scale, pillRect.top + 5 * scale));

    if (event.layout.showDates) {
      final mDate = TMinusCalculator.milestoneDate(targetDate, milestone.offsetDays);
      final dateStr = DateFormat('MMM d').format(mDate);
      final datePainter = TextPainter(
        text: TextSpan(
          text: dateStr,
          style: TextStyle(
            color: palette.secondaryText.withValues(alpha: 0.82 * dimAlpha),
            fontSize: 19 * scale * event.layout.milestoneScale,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      datePainter.paint(canvas, Offset(pillRight - datePainter.width, pillRect.bottom + 4 * scale));
    }

    // Milestone title
    final titleMaxW = math.max(60.0, pillRect.left - x - 16 * scale);
    final isOverdue = TMinusCalculator.isMilestoneOverdue(
      offsetDays: milestone.offsetDays,
      daysRemaining: daysRemaining,
      isCompleted: isDone,
    );
    final titlePainter = TextPainter(
      text: TextSpan(
        text: milestone.title,
        style: TextStyle(
          color: palette.primaryText.withValues(alpha: dimAlpha),
          fontSize: 30 * scale * event.layout.milestoneScale,
          fontWeight: FontWeight.w600,
          decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
          decorationColor: palette.primaryText.withValues(alpha: 0.55),
        ),
      ),
      maxLines: 1,
      ellipsis: '…',
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: titleMaxW);
    titlePainter.paint(canvas, Offset(x, centerY - titlePainter.height / 2));

    if (isOverdue) {
      canvas.drawCircle(
        Offset(pillRect.left - 10 * scale, pillRect.center.dy),
        5 * scale,
        Paint()..color = const Color(0xFFFFB74D),
      );
    }
  }

  static void _paintStaticParticles({
    required ui.Canvas canvas,
    required Size size,
    required String style,
    required double density,
    required Color color,
    required int seed,
  }) {
    final rng = math.Random(seed);
    final count = (12 + density * 44).round();
    final scale = size.width / 1080.0;

    for (var i = 0; i < count; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final baseR = switch (style) {
        'aurora' => (18 + rng.nextDouble() * 44) * scale,
        'embers' => (3 + rng.nextDouble() * 14) * scale,
        'stars' => (1.5 + rng.nextDouble() * 4.5) * scale,
        _ => (2.5 + rng.nextDouble() * 8) * scale,
      };
      final alpha = switch (style) {
        'aurora' => 0.06 + rng.nextDouble() * 0.12,
        _ => 0.18 + rng.nextDouble() * 0.42,
      };
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..maskFilter = style == 'aurora' || style == 'embers'
            ? ui.MaskFilter.blur(ui.BlurStyle.normal, baseR * 0.9)
            : null;
      canvas.drawCircle(Offset(dx, dy), baseR, paint);
    }
  }
}
