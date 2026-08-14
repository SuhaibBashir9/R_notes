import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'screens/home_screen.dart';
import 'utils/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('notesBox');
  await Hive.openBox('settingsBox');

  runApp(const MemoirApp());
}

class MemoirApp extends StatefulWidget {
  const MemoirApp({super.key});

  @override
  State<MemoirApp> createState() => _MemoirAppState();
}

class _MemoirAppState extends State<MemoirApp> {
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
      if (fontScale != null) {
        _fontScale = fontScale;
      }

      if (highContrast != null) {
        _highContrast = highContrast;
      }
    });

    _settingsBox.put('fontScale', _fontScale);
    _settingsBox.put('highContrast', _highContrast);
  }

  ThemeData _lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),

      cardTheme: const CardThemeData(color: AppColors.cardBackground),
    );
  }

  ThemeData _darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: const Color(0xFF111118),

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        surface: const Color(0xFF191923),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111118),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      cardTheme: const CardThemeData(color: Color(0xFF1B1B27)),

      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF1B1B27),
      ),

      dividerTheme: const DividerThemeData(color: Color(0xFF343443)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memoir',

      theme: _lightTheme(),
      darkTheme: _darkTheme(),

      themeMode: _highContrast ? ThemeMode.dark : ThemeMode.light,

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
