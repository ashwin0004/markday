import 'package:material_ui/material_ui.dart';

class MilestoneIconEntry {
  const MilestoneIconEntry({
    required this.key,
    required this.label,
    required this.icon,
    required this.glyph,
  });

  final String key;
  final String label;
  final IconData icon;
  final String glyph;
}

const List<MilestoneIconEntry> kMilestoneIcons = [
  MilestoneIconEntry(key: 'mail', label: 'Mail', icon: Icons.mail_outline_rounded, glyph: '✉'),
  MilestoneIconEntry(key: 'users', label: 'Guests', icon: Icons.groups_outlined, glyph: '👥'),
  MilestoneIconEntry(key: 'utensils', label: 'Menu', icon: Icons.restaurant_rounded, glyph: '🍽'),
  MilestoneIconEntry(key: 'cake', label: 'Dessert', icon: Icons.cake_outlined, glyph: '🍰'),
  MilestoneIconEntry(key: 'sparkles', label: 'Decor', icon: Icons.auto_awesome_rounded, glyph: '✨'),
  MilestoneIconEntry(key: 'shopping_bag', label: 'Shop', icon: Icons.shopping_bag_outlined, glyph: '🛍'),
  MilestoneIconEntry(key: 'flame', label: 'Cook', icon: Icons.local_fire_department_rounded, glyph: '🔥'),
  MilestoneIconEntry(key: 'party_popper', label: 'Celebrate', icon: Icons.celebration_rounded, glyph: '🎉'),
  MilestoneIconEntry(key: 'book_open', label: 'Syllabus', icon: Icons.menu_book_rounded, glyph: '📖'),
  MilestoneIconEntry(key: 'layers', label: 'Theory', icon: Icons.layers_outlined, glyph: '🗂'),
  MilestoneIconEntry(key: 'code', label: 'Labs', icon: Icons.code_rounded, glyph: '💻'),
  MilestoneIconEntry(key: 'file_text', label: 'Papers', icon: Icons.description_outlined, glyph: '📄'),
  MilestoneIconEntry(key: 'target', label: 'Revision', icon: Icons.track_changes_rounded, glyph: '🎯'),
  MilestoneIconEntry(key: 'timer', label: 'Mock', icon: Icons.timer_outlined, glyph: '⏱'),
  MilestoneIconEntry(key: 'bookmark', label: 'Formula', icon: Icons.bookmark_outline_rounded, glyph: '🔖'),
  MilestoneIconEntry(key: 'moon', label: 'Rest', icon: Icons.nightlight_round, glyph: '🌙'),
  MilestoneIconEntry(key: 'graduation_cap', label: 'Exam', icon: Icons.school_outlined, glyph: '🎓'),
  MilestoneIconEntry(key: 'lock', label: 'Freeze', icon: Icons.lock_outline_rounded, glyph: '🔒'),
  MilestoneIconEntry(key: 'palette', label: 'Polish', icon: Icons.palette_outlined, glyph: '🎨'),
  MilestoneIconEntry(key: 'bug', label: 'QA', icon: Icons.bug_report_outlined, glyph: '🐞'),
  MilestoneIconEntry(key: 'globe', label: 'Web', icon: Icons.public_rounded, glyph: '🌐'),
  MilestoneIconEntry(key: 'image', label: 'Assets', icon: Icons.image_outlined, glyph: '🖼'),
  MilestoneIconEntry(key: 'rocket', label: 'Launch', icon: Icons.rocket_launch_rounded, glyph: '🚀'),
  MilestoneIconEntry(key: 'check', label: 'Task', icon: Icons.check_circle_outline_rounded, glyph: '✓'),
];

MilestoneIconEntry lookupMilestoneIcon(String key) {
  return kMilestoneIcons.firstWhere(
    (entry) => entry.key == key,
    orElse: () => kMilestoneIcons.last,
  );
}
