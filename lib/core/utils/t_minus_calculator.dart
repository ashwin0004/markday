class TMinusCalculator {
  const TMinusCalculator._();

  /// Returns a local-timezone midnight-normalized DateTime.
  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  /// Calendar-day difference between [targetDate] and [now] in local timezone.
  ///
  /// Example: 11:30 PM today -> 8:00 AM tomorrow returns `1`, never `0`.
  /// Negative values mean the target date has passed (overdue / T+X).
  static int daysRemaining(DateTime targetDate, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final target = dateOnly(targetDate);
    return target.difference(today).inDays;
  }

  /// Exact display date for a milestone with [offsetDays] before [targetDate].
  static DateTime milestoneDate(DateTime targetDate, int offsetDays) {
    final target = dateOnly(targetDate);
    return DateTime(target.year, target.month, target.day - offsetDays);
  }

  /// Formats a countdown label according to [displayFormat].
  /// Supported formats: `t_minus`, `days_upper`, `days_short`.
  static String formatCountdown(int days, {String displayFormat = 't_minus'}) {
    if (days < 0) {
      final elapsed = days.abs();
      return switch (displayFormat) {
        'days_upper' => '$elapsed ${elapsed == 1 ? 'DAY' : 'DAYS'} SINCE',
        'days_short' => '${elapsed}d ago',
        _ => 'T+$elapsed',
      };
    }
    return switch (displayFormat) {
      'days_upper' => '$days ${days == 1 ? 'DAY' : 'DAYS'}',
      'days_short' => '${days}d to go',
      _ => 'T-$days',
    };
  }

  /// Formats a milestone badge (`T-21`, `T-0`, etc.).
  static String formatMilestoneBadge(int offsetDays) {
    final clamped = offsetDays < 0 ? 0 : offsetDays;
    return 'T-$clamped';
  }

  /// Returns true when a milestone's target day has passed and it is not completed.
  static bool isMilestoneOverdue({
    required int offsetDays,
    required int daysRemaining,
    required bool isCompleted,
  }) {
    return !isCompleted && offsetDays > daysRemaining;
  }

  /// Evenly distributes [count] milestones between [remainingDays] down to `0`.
  static List<int> autoSpaceOffsets({
    required int count,
    required int remainingDays,
  }) {
    if (count <= 0) return const [];
    if (count == 1) return [0];
    final maxDays = remainingDays < 0 ? 0 : remainingDays;
    if (maxDays == 0) {
      return List<int>.filled(count, 0);
    }
    final step = maxDays / (count - 1);
    return List<int>.generate(count, (i) {
      final raw = maxDays - (step * i).round();
      return raw.clamp(0, maxDays);
    });
  }
}
