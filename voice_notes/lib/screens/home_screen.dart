import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/note.dart';
import '../utils/colors.dart';
import 'new_note_screen.dart';
import 'text_note_screen.dart';
import 'table_note_screen.dart';
import 'photo_note_screen.dart';
import 'settings_screen.dart';
import 'checklist_note_screen.dart';

class HomeScreen extends StatefulWidget {
  final double fontScale;
  final bool highContrast;
  final Function({double? fontScale, bool? highContrast}) onSettingsChanged;

  const HomeScreen({
    super.key,
    required this.fontScale,
    required this.highContrast,
    required this.onSettingsChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final Box _notesBox = Hive.box('notesBox');

  void _speakNote(Note note) async {
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    String toSpeak = note.heading;
    if (note.type == 'text' && note.bodyText != null) {
      toSpeak += '. ${note.bodyText}';
    } else if (note.type == 'photo' && (note.caption?.isNotEmpty ?? false)) {
      toSpeak += '. ${note.caption}';
    }
    await _flutterTts.speak(toSpeak);
  }

  void _openNoteScreen(Widget screen) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    if (result != null && result is Note) {
      _notesBox.add(result.toMap());
    }
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.mic, color: AppColors.primary),
              title: const Text('Voice Note'),
              onTap: () {
                Navigator.pop(context);
                _openNoteScreen(const NewNoteScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_fields, color: AppColors.primary),
              title: const Text('Text Note'),
              onTap: () {
                Navigator.pop(context);
                _openNoteScreen(const TextNoteScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart, color: AppColors.primary),
              title: const Text('Table Note'),
              onTap: () {
                Navigator.pop(context);
                _openNoteScreen(const TableNoteScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: AppColors.primary),
              title: const Text('Photo Note'),
              onTap: () {
                Navigator.pop(context);
                _openNoteScreen(const PhotoNoteScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.checklist, color: AppColors.primary),
              title: const Text('Checklist Note'),
              onTap: () {
                Navigator.pop(context);
                _openNoteScreen(const ChecklistNoteScreen());
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          fontScale: widget.fontScale,
          highContrast: widget.highContrast,
          onSettingsChanged: widget.onSettingsChanged,
        ),
      ),
    );
  }

  Widget _buildPreview(Note note) {
    switch (note.type) {
      case 'checklist':
        final items = note.checklistItems ?? [];
        final done = items.where((i) => i['checked'] == true).length;
        return Text(
          '$done/${items.length} checked',
          style: const TextStyle(color: AppColors.textMuted),
        );
      case 'table':
        return const Text(
          'Table note',
          style: TextStyle(color: AppColors.textMuted),
        );
      case 'photo':
        return Row(
          children: [
            if (note.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(note.imagePath!),
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                note.caption?.isNotEmpty == true ? note.caption! : 'Photo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        );
      default:
        return Text(
          note.bodyText ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textMuted),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,

        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              width: 38,
              height: 38,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 10),

            const Text(
              'VoiceNotes',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _notesBox.listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notes, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'No notes yet',
                    style: TextStyle(fontSize: 18, color: AppColors.textMuted),
                  ),
                  const Text('Tap + to create one'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final note = Note.fromMap(box.getAt(index));
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  title: Text(
                    note.heading,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: _buildPreview(note),
                  ),
                  onTap: () => _speakNote(note),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: Colors.grey.shade400,
                    ),
                    onPressed: () => box.deleteAt(index),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddOptions,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
