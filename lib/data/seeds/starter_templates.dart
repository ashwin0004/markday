import '../../core/utils/t_minus_calculator.dart';
import '../../domain/models/countdown_event.dart';

class StarterTemplates {
  const StarterTemplates._();

  static DateTime _nextOrFallback(int month, int day, {int fallbackDays = 21}) {
    final now = TMinusCalculator.dateOnly(DateTime.now());
    final candidate = DateTime(now.year, month, day, 18, 0);
    if (candidate.isAfter(now)) return candidate;
    return DateTime(now.year, now.month, now.day + fallbackDays, 18, 0);
  }

  static CountdownEvent friendsgiving({String id = 'evt_friendsgiving_01'}) {
    return CountdownEvent(
      id: id,
      title: 'Friendsgiving',
      subtitle: 'Feast, games & good company',
      targetDate: _nextOrFallback(11, 26, fallbackDays: 21),
      displayFormat: 't_minus',
      footerText: 'Hosted with love',
      themeId: 'friendsgiving_glow',
      layout: const LayoutConfig(
        cardStyle: 'single_glass',
        fontPairingId: 'editorial_serif_sans',
      ),
      particles: const ParticleConfig(style: 'embers', density: 0.55, speed: 0.45),
      milestones: const [
        Milestone(id: 'ms_fg_1', title: 'Send Invites', offsetDays: 21, iconKey: 'mail', isCompleted: true, sortOrder: 0),
        Milestone(id: 'ms_fg_2', title: 'Confirm Guest Headcount', offsetDays: 14, iconKey: 'users', isCompleted: true, sortOrder: 1),
        Milestone(id: 'ms_fg_3', title: 'Plan Menu & Potluck', offsetDays: 10, iconKey: 'utensils', sortOrder: 2),
        Milestone(id: 'ms_fg_4', title: 'Assign Drinks & Desserts', offsetDays: 7, iconKey: 'cake', sortOrder: 3),
        Milestone(id: 'ms_fg_5', title: 'Order Tableware & Decor', offsetDays: 5, iconKey: 'sparkles', sortOrder: 4),
        Milestone(id: 'ms_fg_6', title: 'Grocery Run & Prep List', offsetDays: 3, iconKey: 'shopping_bag', sortOrder: 5),
        Milestone(id: 'ms_fg_7', title: 'Brine, Bake & Chill Drinks', offsetDays: 1, iconKey: 'flame', sortOrder: 6),
        Milestone(id: 'ms_fg_8', title: 'Host Friendsgiving Feast', offsetDays: 0, iconKey: 'party_popper', sortOrder: 7),
      ],
    );
  }

  static CountdownEvent examPrep({String id = 'evt_exam_prep_01'}) {
    final now = TMinusCalculator.dateOnly(DateTime.now());
    final target2027 = DateTime(2027, 1, 15, 9, 0);
    final effective = target2027.isAfter(now)
        ? target2027
        : DateTime(now.year, now.month, now.day + 24, 9, 0);

    return CountdownEvent(
      id: id,
      title: 'Semester Finals',
      subtitle: 'Stay consistent, peak on time',
      targetDate: effective,
      displayFormat: 't_minus',
      footerText: 'One focused block at a time',
      themeId: 'aurora_emerald',
      layout: const LayoutConfig(
        cardStyle: 'floating_pills',
        fontPairingId: 'minimal_geometric',
      ),
      particles: const ParticleConfig(style: 'aurora', density: 0.45, speed: 0.35),
      milestones: const [
        Milestone(id: 'ms_ex_1', title: 'Map Syllabus', offsetDays: 24, iconKey: 'book_open', isCompleted: true, sortOrder: 0),
        Milestone(id: 'ms_ex_2', title: 'Core Theory Review', offsetDays: 19, iconKey: 'layers', sortOrder: 1),
        Milestone(id: 'ms_ex_3', title: 'Lab & Problem Sets', offsetDays: 15, iconKey: 'code', sortOrder: 2),
        Milestone(id: 'ms_ex_4', title: 'Past Papers Round 1', offsetDays: 11, iconKey: 'file_text', sortOrder: 3),
        Milestone(id: 'ms_ex_5', title: 'Weak-Area Revision', offsetDays: 8, iconKey: 'target', sortOrder: 4),
        Milestone(id: 'ms_ex_6', title: 'Timed Mock Test', offsetDays: 5, iconKey: 'timer', sortOrder: 5),
        Milestone(id: 'ms_ex_7', title: 'Formula Sheet Lock', offsetDays: 2, iconKey: 'bookmark', sortOrder: 6),
        Milestone(id: 'ms_ex_8', title: 'Rest & Final Check', offsetDays: 1, iconKey: 'moon', sortOrder: 7),
        Milestone(id: 'ms_ex_9', title: 'Exam Day', offsetDays: 0, iconKey: 'graduation_cap', sortOrder: 8),
      ],
    );
  }

  static CountdownEvent productLaunch({String id = 'evt_launch_01'}) {
    final now = TMinusCalculator.dateOnly(DateTime.now());
    return CountdownEvent(
      id: id,
      title: 'v1.0 Launch',
      subtitle: 'Ship clean & loud',
      targetDate: DateTime(now.year, now.month, now.day + 30, 10, 0),
      displayFormat: 'days_upper',
      footerText: 'Build • Polish • Ship',
      themeId: 'cyber_neon_night',
      layout: const LayoutConfig(
        cardStyle: 'split_timeline',
        fontPairingId: 'bold_display_mono',
      ),
      particles: const ParticleConfig(style: 'sparkles', density: 0.5, speed: 0.5),
      milestones: const [
        Milestone(id: 'ms_ln_1', title: 'Freeze Scope', offsetDays: 28, iconKey: 'lock', isCompleted: true, sortOrder: 0),
        Milestone(id: 'ms_ln_2', title: 'UI Polish', offsetDays: 20, iconKey: 'palette', sortOrder: 1),
        Milestone(id: 'ms_ln_3', title: 'Beta QA', offsetDays: 12, iconKey: 'bug', sortOrder: 2),
        Milestone(id: 'ms_ln_4', title: 'Landing Page', offsetDays: 7, iconKey: 'globe', sortOrder: 3),
        Milestone(id: 'ms_ln_5', title: 'Store Assets', offsetDays: 3, iconKey: 'image', sortOrder: 4),
        Milestone(id: 'ms_ln_6', title: 'Release Tag', offsetDays: 0, iconKey: 'rocket', sortOrder: 5),
      ],
    );
  }

  static List<CountdownEvent> buildInitialEvents() => [
        friendsgiving(),
        examPrep(),
        productLaunch(),
      ];
}
