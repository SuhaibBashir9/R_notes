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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          // ------------------------------------------------------------
          // APPEARANCE
          // ------------------------------------------------------------
          _sectionTitle(context, 'Appearance'),

          const SizedBox(height: 10),

          _settingCard(
            context,
            icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            iconColor: colors.primary,
            title: 'Dark Mode',
            subtitle: isDark
                ? 'Memoir is using dark mode'
                : 'Memoir is using light mode',
            trailing: Switch(
              value: highContrast,
              onChanged: (value) {
                onSettingsChanged(highContrast: value);
              },
            ),
          ),

          const SizedBox(height: 24),

          // ------------------------------------------------------------
          // TEXT
          // ------------------------------------------------------------
          _sectionTitle(context, 'Text'),

          const SizedBox(height: 10),

          _settingCard(
            context,
            icon: Icons.text_fields_rounded,
            iconColor: colors.primary,
            title: 'Text Size',
            subtitle: '${(fontScale * 100).round()}%',

            trailing: const SizedBox.shrink(),
          ),

          const SizedBox(height: 4),

          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                children: [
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

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'A',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'A',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'A',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ------------------------------------------------------------
          // PREVIEW
          // ------------------------------------------------------------
          _sectionTitle(context, 'Preview'),

          const SizedBox(height: 10),

          Card(
            elevation: 0,
            color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A note worth remembering',
                    style: TextStyle(
                      fontSize: 18 * fontScale,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'This is how your notes will look with the current text size.',
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.5,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // ------------------------------------------------------------
          // APP INFO
          // ------------------------------------------------------------
          Center(
            child: Column(
              children: [
                Text(
                  'memoir',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colors.primary,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Your thoughts. Your memories.',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // SECTION TITLE
  // ------------------------------------------------------------

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SETTING CARD
  // ------------------------------------------------------------

  Widget _settingCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            trailing,
          ],
        ),
      ),
    );
  }
}
