import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'services/background_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ensure offline-first behavior: never fail if Google Fonts cannot reach the network.
  GoogleFonts.config.allowRuntimeFetching = true;
  await BackgroundSyncService.initialize();

  runApp(const ProviderScope(child: MarkDayApp()));
}
