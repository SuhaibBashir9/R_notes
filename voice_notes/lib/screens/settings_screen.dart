import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final double fontScale;
  final bool highContrast;
  final Function({double? fontScale, bool? highContrast}) onSettingsChanged;

  const SettingsScreen({
    super.key,
    required this.fontScale,
    required this.highContrast,
    required this.onSettingsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Text Size',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: fontScale,
            min: 0.8,
            max: 2.0,
            divisions: 6,
            label: '${(fontScale * 100).round()}%',
            onChanged: (value) {
              onSettingsChanged(fontScale: value);
            },
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text(
              'High Contrast Mode',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text('Dark background, easier for low vision'),
            value: highContrast,
            onChanged: (value) {
              onSettingsChanged(highContrast: value);
            },
          ),
        ],
      ),
    );
  }
}
