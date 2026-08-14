import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/colors.dart';

class TableNoteScreen extends StatefulWidget {
  const TableNoteScreen({super.key});

  @override
  State<TableNoteScreen> createState() => _TableNoteScreenState();
}

class _TableNoteScreenState extends State<TableNoteScreen> {
  final _headingController = TextEditingController();
  final List<List<TextEditingController>> _cells = [
    [TextEditingController(), TextEditingController()],
    [TextEditingController(), TextEditingController()],
  ];

  void _addRow() {
    setState(() {
      _cells.add(
        List.generate(_cells[0].length, (_) => TextEditingController()),
      );
    });
  }

  void _addColumn() {
    setState(() {
      for (var row in _cells) {
        row.add(TextEditingController());
      }
    });
  }

  void _save() {
    final data = _cells.map((row) => row.map((c) => c.text).toList()).toList();
    Navigator.pop(
      context,
      Note(
        heading: _headingController.text.trim().isEmpty
            ? 'Untitled Table'
            : _headingController.text.trim(),
        type: 'table',
        tableData: data,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Table Note'),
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
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  children: _cells
                      .map(
                        (row) => Row(
                          children: row
                              .map(
                                (controller) => Container(
                                  width: 100,
                                  padding: const EdgeInsets.all(4),
                                  child: TextField(
                                    controller: controller,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      contentPadding: const EdgeInsets.all(8),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _addRow,
                  icon: const Icon(Icons.add),
                  label: const Text('Row'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _addColumn,
                  icon: const Icon(Icons.add),
                  label: const Text('Column'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
