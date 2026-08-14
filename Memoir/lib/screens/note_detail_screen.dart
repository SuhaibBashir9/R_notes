import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';

import '../models/note.dart';

class NoteDetailScreen extends StatefulWidget {
  final Note note;

  // Called whenever the pin state changes.
  final Future<void> Function(Note note)? onPinChanged;

  const NoteDetailScreen({super.key, required this.note, this.onPinChanged});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  late Note _note;

  bool _isSpeaking = false;
  bool _savingPin = false;

  @override
  void initState() {
    super.initState();

    _note = widget.note;

    _flutterTts.setCompletionHandler(() {
      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });
    });
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  // ==========================================================
  // READ ALOUD
  // ==========================================================

  String _buildSpeechText() {
    final buffer = StringBuffer(_note.heading);

    switch (_note.type) {
      case 'text':
        if (_note.bodyText != null && _note.bodyText!.isNotEmpty) {
          buffer.write('. ${_note.bodyText}');
        }
        break;

      case 'photo':
        if (_note.caption != null && _note.caption!.isNotEmpty) {
          buffer.write('. ${_note.caption}');
        }
        break;

      case 'checklist':
        for (final item in _note.checklistItems ?? []) {
          buffer.write(
            '. ${item['checked'] == true ? 'Done: ' : 'To do: '}${item['text']}',
          );
        }
        break;

      case 'table':
        for (final row in _note.tableData ?? []) {
          buffer.write('. ${row.join(', ')}');
        }
        break;
    }

    return buffer.toString();
  }

  Future<void> _toggleSpeak() async {
    if (_isSpeaking) {
      await _flutterTts.stop();

      if (!mounted) return;

      setState(() {
        _isSpeaking = false;
      });

      return;
    }

    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);

    if (!mounted) return;

    setState(() {
      _isSpeaking = true;
    });

    await _flutterTts.speak(_buildSpeechText());
  }

  // ==========================================================
  // PIN / UNPIN
  // ==========================================================

  Future<void> _togglePin() async {
    if (_savingPin) return;

    final updatedNote = Note(
      heading: _note.heading,
      type: _note.type,
      bodyText: _note.bodyText,
      tableData: _note.tableData,
      imagePath: _note.imagePath,
      caption: _note.caption,
      checklistItems: _note.checklistItems,
      createdAt: _note.createdAt,
      category: _note.category,
      isPinned: !_note.isPinned,
      isFavorite: _note.isFavorite,
    );

    setState(() {
      _savingPin = true;
      _note = updatedNote;
    });

    try {
      if (widget.onPinChanged != null) {
        await widget.onPinChanged!(updatedNote);
      }
    } finally {
      if (mounted) {
        setState(() {
          _savingPin = false;
        });
      }
    }
  }

  // ==========================================================
  // FAVORITE
  // ==========================================================

  Future<void> _toggleFavorite() async {
    final updatedNote = Note(
      heading: _note.heading,
      type: _note.type,
      bodyText: _note.bodyText,
      tableData: _note.tableData,
      imagePath: _note.imagePath,
      caption: _note.caption,
      checklistItems: _note.checklistItems,
      createdAt: _note.createdAt,
      category: _note.category,
      isPinned: _note.isPinned,
      isFavorite: !_note.isFavorite,
    );

    setState(() {
      _note = updatedNote;
    });

    if (widget.onPinChanged != null) {
      await widget.onPinChanged!(updatedNote);
    }
  }

  // ==========================================================
  // EDIT
  // ==========================================================

  Future<void> _editMemory() async {
    final updated = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => EditMemoryScreen(note: _note)),
    );

    if (!mounted || updated == null) {
      return;
    }

    final finalNote = Note(
      heading: updated.heading,
      type: updated.type,
      bodyText: updated.bodyText,
      tableData: updated.tableData,
      imagePath: updated.imagePath,
      caption: updated.caption,
      checklistItems: updated.checklistItems,
      createdAt: updated.createdAt,
      category: updated.category,
      isPinned: _note.isPinned,
      isFavorite: _note.isFavorite,
    );

    Navigator.pop(context, finalNote);
  }

  // ==========================================================
  // DELETE
  // ==========================================================

  Future<void> _deleteMemory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete memory?'),
          content: const Text('This memory will be permanently deleted.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    Navigator.pop(context, const MemoryDeleteResult());
  }

  // ==========================================================
  // CONTENT
  // ==========================================================

  Widget _buildContent() {
    final colors = Theme.of(context).colorScheme;

    // PHOTO
    if (_note.type == 'photo') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_note.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(_note.imagePath!),
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          if (_note.caption != null && _note.caption!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              _note.caption!,
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
                color: colors.onSurface,
              ),
            ),
          ],
        ],
      );
    }

    // CHECKLIST
    if (_note.type == 'checklist') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: (_note.checklistItems ?? [])
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      item['checked'] == true
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['text'] ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          color: colors.onSurface,
                          decoration: item['checked'] == true
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      );
    }

    // TABLE
    if (_note.type == 'table') {
      final rows = _note.tableData ?? [];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          border: TableBorder.all(color: colors.outline),
          children: rows
              .map(
                (row) => TableRow(
                  children: row
                      .map(
                        (cell) => Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            cell,
                            style: TextStyle(color: colors.onSurface),
                          ),
                        ),
                      )
                      .toList(),
                ),
              )
              .toList(),
        ),
      );
    }

    // TEXT
    return Text(
      _note.bodyText ?? '',
      style: TextStyle(fontSize: 17, height: 1.5, color: colors.onSurface),
    );
  }

  // ==========================================================
  // CATEGORY ICON
  // ==========================================================

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Personal':
        return Icons.person_rounded;
      case 'Study':
        return Icons.school_rounded;
      case 'Work':
        return Icons.work_rounded;
      case 'Travel':
        return Icons.flight_rounded;
      case 'Ideas':
        return Icons.lightbulb_rounded;
      case 'Important':
        return Icons.star_rounded;
      default:
        return Icons.folder_rounded;
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date = _note.createdAt;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Memory',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          // EDIT
          IconButton(
            tooltip: 'Edit memory',
            onPressed: _editMemory,
            icon: const Icon(Icons.edit_rounded),
          ),

          // FAVORITE
          IconButton(
            tooltip: _note.isFavorite
                ? 'Remove from favorites'
                : 'Add to favorites',
            onPressed: _toggleFavorite,
            icon: Icon(
              _note.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
          ),

          // PIN / UNPIN
          IconButton(
            tooltip: _note.isPinned ? 'Unpin memory' : 'Pin memory',
            onPressed: _savingPin ? null : _togglePin,
            icon: Icon(
              _note.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            ),
          ),

          // DELETE
          IconButton(
            tooltip: 'Delete memory',
            onPressed: _deleteMemory,
            icon: const Icon(Icons.delete_outline_rounded),
          ),

          const SizedBox(width: 6),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _note.heading,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            // CATEGORY
            Row(
              children: [
                Icon(
                  _categoryIcon(_note.category),
                  size: 15,
                  color: colors.primary,
                ),
                const SizedBox(width: 5),
                Text(
                  _note.category,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            // DATE + TIME
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  '${date.hour.toString().padLeft(2, '0')}:'
                  '${date.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            Expanded(child: SingleChildScrollView(child: _buildContent())),
          ],
        ),
      ),

      // READ ALOUD
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleSpeak,
        backgroundColor: _isSpeaking ? colors.secondary : colors.primary,
        foregroundColor: Colors.white,
        icon: Icon(_isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded),
        label: Text(_isSpeaking ? 'Stop' : 'Read Aloud'),
      ),
    );
  }
}

// ============================================================
// DELETE RESULT
// ============================================================

class MemoryDeleteResult {
  const MemoryDeleteResult();
}

// ============================================================
// EDIT MEMORY SCREEN
// ============================================================

class EditMemoryScreen extends StatefulWidget {
  final Note note;

  const EditMemoryScreen({super.key, required this.note});

  @override
  State<EditMemoryScreen> createState() => _EditMemoryScreenState();
}

class _EditMemoryScreenState extends State<EditMemoryScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _memoryController;
  late final TextEditingController _captionController;

  late DateTime _selectedDateTime;

  File? _selectedImage;

  late String _selectedCategory;

  static const List<String> _categories = [
    'Personal',
    'Study',
    'Work',
    'Travel',
    'Ideas',
    'Important',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.note.heading);

    _memoryController = TextEditingController(text: widget.note.bodyText ?? '');

    _captionController = TextEditingController(text: widget.note.caption ?? '');

    _selectedDateTime = widget.note.createdAt;

    final existingCategory = widget.note.category;

    _selectedCategory = _categories.contains(existingCategory)
        ? existingCategory
        : 'Other';

    if (widget.note.imagePath != null) {
      _selectedImage = File(widget.note.imagePath!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _memoryController.dispose();
    _captionController.dispose();

    super.dispose();
  }

  // ==========================================================
  // CATEGORY ICON
  // ==========================================================

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Personal':
        return Icons.person_rounded;
      case 'Study':
        return Icons.school_rounded;
      case 'Work':
        return Icons.work_rounded;
      case 'Travel':
        return Icons.flight_rounded;
      case 'Ideas':
        return Icons.lightbulb_rounded;
      case 'Important':
        return Icons.star_rounded;
      default:
        return Icons.folder_rounded;
    }
  }

  // ==========================================================
  // PICK PHOTO
  // ==========================================================

  Future<void> _pickNewPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _selectedImage = File(picked.path);
    });
  }

  // ==========================================================
  // DATE
  // ==========================================================

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  // ==========================================================
  // TIME
  // ==========================================================

  Future<void> _chooseTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  // ==========================================================
  // SAVE
  // ==========================================================

  void _saveChanges() {
    final name = _nameController.text.trim();

    // ----------------------------------------------------------
    // PHOTO
    // ----------------------------------------------------------

    if (widget.note.type == 'photo') {
      if (_selectedImage == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please choose a photo.')));

        return;
      }

      Navigator.pop(
        context,
        Note(
          heading: name.isEmpty ? 'Untitled Photo' : name,
          type: 'photo',
          imagePath: _selectedImage!.path,
          caption: _captionController.text.trim(),
          createdAt: _selectedDateTime,
          category: _selectedCategory,
          isPinned: widget.note.isPinned,
          isFavorite: widget.note.isFavorite,
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // TEXT
    // ----------------------------------------------------------

    final memory = _memoryController.text.trim();

    if (memory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your memory cannot be empty.')),
      );

      return;
    }

    Navigator.pop(
      context,
      Note(
        heading: name.isEmpty ? 'Untitled Memory' : name,
        type: widget.note.type,
        bodyText: memory,
        tableData: widget.note.tableData,
        imagePath: widget.note.imagePath,
        caption: widget.note.caption,
        checklistItems: widget.note.checklistItems,
        createdAt: _selectedDateTime,
        category: _selectedCategory,
        isPinned: widget.note.isPinned,
        isFavorite: widget.note.isFavorite,
      ),
    );
  }

  // ==========================================================
  // BUILD EDIT SCREEN
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date = _selectedDateTime;
    final isPhoto = widget.note.type == 'photo';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Memory',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------
              // MEMORY NAME
              // ------------------------------------------------
              Text(
                'Memory name',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Name your memory',
                  prefixIcon: const Icon(Icons.bookmark_outline_rounded),
                  filled: true,
                  fillColor: colors.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------
              // CATEGORY
              // ------------------------------------------------
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(
                    _categoryIcon(_selectedCategory),
                    color: colors.primary,
                  ),
                  filled: true,
                  fillColor: colors.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              // ------------------------------------------------
              // PHOTO
              // ------------------------------------------------
              if (isPhoto) ...[
                Text(
                  'Photo',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: GestureDetector(
                    onTap: _pickNewPhoto,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.outline.withValues(alpha: 0.12),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _selectedImage == null
                          ? const Center(
                              child: Icon(
                                Icons.add_photo_alternate_rounded,
                                size: 45,
                              ),
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.file(_selectedImage!, fit: BoxFit.cover),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.6,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      onPressed: _pickNewPhoto,
                                      icon: const Icon(
                                        Icons.edit_rounded,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                TextField(
                  controller: _captionController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Add a caption',
                    prefixIcon: const Icon(Icons.short_text_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ]
              // ------------------------------------------------
              // TEXT
              // ------------------------------------------------
              else ...[
                Text(
                  'Your memory',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.outline.withValues(alpha: 0.12),
                      ),
                    ),
                    child: TextField(
                      controller: _memoryController,
                      expands: true,
                      maxLines: null,
                      minLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Write your memory here...',
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // ------------------------------------------------
              // DATE + TIME
              // ------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _chooseDate,
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text(
                        '${date.day}/'
                        '${date.month}/'
                        '${date.year}',
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _chooseTime,
                      icon: const Icon(Icons.access_time_rounded),
                      label: Text(
                        '${date.hour.toString().padLeft(2, '0')}:'
                        '${date.minute.toString().padLeft(2, '0')}',
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------
              // SAVE
              // ------------------------------------------------
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: _saveChanges,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
