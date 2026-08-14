import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF8F7FC);
  static const cardBackground = Colors.white;
  static const primary = Color(0xFF6C63FF);
  static const primaryDark = Color(0xFF4A42D4);
  static const textDark = Color(0xFF1E1E2E);
  static const textMuted = Color(0xFF8B8B9E);
  static const secondary = Color(0xFF9C5CFF);

  // Note type accent colors
  static const textNote = Color(0xFFFFD3B6);
  static const tableNote = Color(0xFFB5E8D5);
  static const photoNote = Color(0xFFFFC1CC);
  static const checklistNote = Color(0xFFB8D8FF);
  static const accent = Color(0xFF9C5CFF);

  static Color forType(String type) {
    switch (type) {
      case 'table':
        return tableNote;
      case 'photo':
        return photoNote;
      case 'checklist':
        return checklistNote;
      default:
        return textNote;
    }
  }

  static IconData iconForType(String type) {
    switch (type) {
      case 'table':
        return Icons.table_chart_rounded;
      case 'photo':
        return Icons.photo_rounded;
      case 'checklist':
        return Icons.checklist_rounded;
      default:
        return Icons.notes_rounded;
    }
  }
}
