import '../../domain/models/countdown_event.dart';

class VibePack {
  const VibePack({
    required this.id,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.themeId,
    required this.particleStyle,
    required this.fontPairingId,
    required this.footerQuote,
    required this.defaultDays,
    required this.milestones,
  });

  final String id;
  final String emoji;
  final String title;
  final String subtitle;
  final String themeId;
  final String particleStyle;
  final String fontPairingId;
  final String footerQuote;
  final int defaultDays;
  final List<({String title, int offsetDays, String iconKey})> milestones;

  CountdownEvent toEvent(String eventId) {
    final now = DateTime.now();
    final target = DateTime(now.year, now.month, now.day + defaultDays, 18, 0);
    return CountdownEvent(
      id: eventId,
      title: title,
      subtitle: subtitle,
      targetDate: target,
      footerText: footerQuote,
      themeId: themeId,
      layout: LayoutConfig(fontPairingId: fontPairingId),
      particles: ParticleConfig(style: particleStyle, density: 0.6, speed: 0.55),
      milestones: [
        for (var i = 0; i < milestones.length; i++)
          Milestone(
            id: 'ms_${eventId}_$i',
            title: milestones[i].title,
            offsetDays: milestones[i].offsetDays,
            iconKey: milestones[i].iconKey,
            sortOrder: i,
          ),
      ],
    );
  }
}

const List<VibePack> kVibePacks = [
  VibePack(
    id: 'birthday_bash',
    emoji: '🎂',
    title: 'Birthday Bash',
    subtitle: 'Cake, candles & besties',
    themeId: 'sunset_berry_pop',
    particleStyle: 'sparkles',
    fontPairingId: 'rounded_friendly',
    footerQuote: 'Make a wish & shine bright',
    defaultDays: 14,
    milestones: [
      (title: 'Pick Theme & Outfit', offsetDays: 12, iconKey: 'palette'),
      (title: 'Send Party Invites', offsetDays: 9, iconKey: 'mail'),
      (title: 'Order Cake & Decor', offsetDays: 5, iconKey: 'cake'),
      (title: 'Confirm Playlist', offsetDays: 2, iconKey: 'sparkles'),
      (title: 'Party Time!', offsetDays: 0, iconKey: 'party_popper'),
    ],
  ),
  VibePack(
    id: 'dream_trip',
    emoji: '✈️',
    title: 'Dream Trip',
    subtitle: 'Passport ready, vibes high',
    themeId: 'aurora_emerald',
    particleStyle: 'aurora',
    fontPairingId: 'minimal_geometric',
    footerQuote: 'Adventure is calling',
    defaultDays: 21,
    milestones: [
      (title: 'Book Stay & Tickets', offsetDays: 20, iconKey: 'globe'),
      (title: 'Plan Itinerary', offsetDays: 14, iconKey: 'layers'),
      (title: 'Pack Essentials', offsetDays: 4, iconKey: 'shopping_bag'),
      (title: 'Check-In Online', offsetDays: 1, iconKey: 'timer'),
      (title: 'Takeoff Day!', offsetDays: 0, iconKey: 'rocket'),
    ],
  ),
  VibePack(
    id: 'wedding_glow',
    emoji: '💍',
    title: 'Wedding Glow',
    subtitle: 'Forever starts soon',
    themeId: 'midnight_indigo_gold',
    particleStyle: 'stars',
    fontPairingId: 'editorial_serif_sans',
    footerQuote: 'Two hearts, one story',
    defaultDays: 30,
    milestones: [
      (title: 'Final Guest List', offsetDays: 28, iconKey: 'users'),
      (title: 'Outfit Fitting', offsetDays: 18, iconKey: 'sparkles'),
      (title: 'Confirm Vendors', offsetDays: 10, iconKey: 'check'),
      (title: 'Rehearsal Dinner', offsetDays: 1, iconKey: 'utensils'),
      (title: 'The Big Day', offsetDays: 0, iconKey: 'party_popper'),
    ],
  ),
  VibePack(
    id: 'fitness_goal',
    emoji: '🔥',
    title: 'Fitness Goal',
    subtitle: 'Show up every single day',
    themeId: 'cyber_neon_night',
    particleStyle: 'embers',
    fontPairingId: 'bold_display_mono',
    footerQuote: 'Small reps, big results',
    defaultDays: 30,
    milestones: [
      (title: 'Set Baseline Stats', offsetDays: 28, iconKey: 'target'),
      (title: 'Week 1 Streak', offsetDays: 21, iconKey: 'flame'),
      (title: 'Halfway Check-In', offsetDays: 15, iconKey: 'timer'),
      (title: 'Peak Week Push', offsetDays: 5, iconKey: 'rocket'),
      (title: 'Goal Day!', offsetDays: 0, iconKey: 'party_popper'),
    ],
  ),
];

/// Returns an uplifting daily motivational line based on days left.
String dailyMotivationFor(int daysRemaining) {
  const quotes = [
    'Today is the day — enjoy every moment! 🎉',
    'One sleep away. You’ve got this! ✨',
    'Final stretch — keep the energy high! 🔥',
    'Small steps today, huge celebration soon.',
    'Momentum is on your side. Keep going!',
    'Exciting days are right around the corner.',
    'Stay consistent — future you will thank you.',
  ];
  if (daysRemaining <= 0) return quotes[0];
  if (daysRemaining == 1) return quotes[1];
  if (daysRemaining <= 3) return quotes[2];
  return quotes[daysRemaining % quotes.length];
}

/// Counts consecutive completed milestones from the top of the list.
int milestoneStreakCount(List<Milestone> milestones) {
  var streak = 0;
  for (final m in milestones) {
    if (m.isCompleted) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}
