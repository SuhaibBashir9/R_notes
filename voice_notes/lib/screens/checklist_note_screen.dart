import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/colors.dart';

class ChecklistNoteScreen extends StatefulWidget {
  const ChecklistNoteScreen({super.key});

  @override
  State<ChecklistNoteScreen> createState() => _ChecklistNoteScreenState();
}

class _ChecklistNoteScreenState extends State<ChecklistNoteScreen> {
  final _headingController = TextEditingController();
  final List<TextEditingController> _itemControllers = [
    TextEditingController(),
  ];
  final List<bool> _checked = [false];

  void _addItem() {
    setState(() {
      _itemControllers.add(TextEditingController());
      _checked.add(false);
    });
  }

  void _save() {
    final items = <Map<String, dynamic>>[];
    for (int i = 0; i < _itemControllers.length; i++) {
      if (_itemControllers[i].text.trim().isNotEmpty) {
        items.add({
          'text': _itemControllers[i].text.trim(),
          'checked': _checked[i],
        });
      }
    }
    if (items.isEmpty) return;
    Navigator.pop(
      context,
      Note(
        heading: _headingController.text.trim().isEmpty
            ? 'Untitled Checklist'
            : _headingController.text.trim(),
        type: 'checklist',
        checklistItems: items,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checklist Note'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
              child: ListView.builder(
                itemCount: _itemControllers.length,
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Checkbox(
                        value: _checked[index],
                        onChanged: (val) =>
                            setState(() => _checked[index] = val ?? false),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _itemControllers[index],
                          decoration: InputDecoration(
                            hintText: 'Item ${index + 1}',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            TextButton.icon(
              onPressed: _addItem,
              icon: const Icon(Icons.add),
              label: const Text('Add item'),
            ),
          ],
        ),
      ),
    );
  }
}
