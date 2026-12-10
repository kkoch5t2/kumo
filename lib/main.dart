import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/state.dart';
import 'services/platform.dart';
import 'ui/fx.dart';
import 'ui/home.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['M PLUS Rounded 1c'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final state = AppState();
  await state.load();
  Sfx.enabled = state.sound;
  runApp(KumoApp(state: state));
  if (state.onboarded) {
    // Re-arm the daily reminder (time zone or OS may have changed since last launch).
    Reminder.schedule(on: state.reminder, hhmm: state.time);
  }
}

class KumoApp extends StatelessWidget {
  const KumoApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kumo',
    debugShowCheckedModeBanner: false,
    theme: kumoTheme(Brightness.light),
    darkTheme: kumoTheme(Brightness.dark),
    builder: (context, child) => Fx.wrap(child ?? const SizedBox()),
    home: HomeScreen(state: state),
  );
}
