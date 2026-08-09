import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/colors.dart';

class TextNoteScreen extends StatefulWidget {
  const TextNoteScreen({super.key});

  @override
  State<TextNoteScreen> createState() => _TextNoteScreenState();
}

class _TextNoteScreenState extends State<TextNoteScreen> {
  final _headingController = TextEditingController();
  final _bodyController = TextEditingController();

  void _save() {
    if (_bodyController.text.trim().isEmpty) return;
    Navigator.pop(
      context,
      Note(
        heading: _headingController.text.trim().isEmpty
            ? 'Untitled'
            : _headingController.text.trim(),
        type: 'text',
        bodyText: _bodyController.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Text Note'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _headingController,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              decoration: const InputDecoration(
                hintText: 'Heading',
                border: InputBorder.none,
              ),
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: _bodyController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(fontSize: 16, color: AppColors.textDark),
                decoration: const InputDecoration(
                  hintText: 'Start writing...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
