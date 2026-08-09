import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('notesBox');
  await Hive.openBox('settingsBox');
  runApp(const VoiceNotesApp());
}

class VoiceNotesApp extends StatefulWidget {
  const VoiceNotesApp({super.key});

  @override
  State<VoiceNotesApp> createState() => _VoiceNotesAppState();
}

class _VoiceNotesAppState extends State<VoiceNotesApp> {
  final Box _settingsBox = Hive.box('settingsBox');
  late double _fontScale;
  late bool _highContrast;

  @override
  void initState() {
    super.initState();
    _fontScale = _settingsBox.get('fontScale', defaultValue: 1.0);
    _highContrast = _settingsBox.get('highContrast', defaultValue: false);
  }

  void _updateSettings({double? fontScale, bool? highContrast}) {
    setState(() {
      if (fontScale != null) _fontScale = fontScale;
      if (highContrast != null) _highContrast = highContrast;
    });
    _settingsBox.put('fontScale', _fontScale);
    _settingsBox.put('highContrast', _highContrast);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoiceNotes',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
        brightness: _highContrast ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: _highContrast
            ? Colors.black
            : Colors.grey.shade100,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(_fontScale)),
          child: child!,
        );
      },
      home: HomeScreen(
        fontScale: _fontScale,
        highContrast: _highContrast,
        onSettingsChanged: _updateSettings,
      ),
    );
  }
}
