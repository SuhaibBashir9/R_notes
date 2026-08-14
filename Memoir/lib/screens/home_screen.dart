import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/note.dart';
import '../utils/colors.dart';
import 'text_note_screen.dart';
import 'photo_note_screen.dart';
import 'note_detail_screen.dart';
import 'settings_screen.dart';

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
  final Box _notesBox = Hive.box('notesBox');

  final TextEditingController _searchController = TextEditingController();

  bool _isSearching = false;

  String get _searchQuery => _searchController.text.trim().toLowerCase();

  static const List<String> _categories = [
    'All',
    'Personal',
    'Work',
    'Study',
    'Important',
    'Other',
  ];

  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _startSearch() {
    setState(() {
      _isSearching = true;
    });
  }

  void _stopSearch() {
    _searchController.clear();

    setState(() {
      _isSearching = false;
    });
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {});
  }

  bool _matchesSearch(Note note) {
    if (_searchQuery.isEmpty) {
      return true;
    }

    final heading = note.heading.toLowerCase();
    final body = (note.bodyText ?? '').toLowerCase();
    final caption = (note.caption ?? '').toLowerCase();

    return heading.contains(_searchQuery) ||
        body.contains(_searchQuery) ||
        caption.contains(_searchQuery);
  }

  // ============================================================
  // CATEGORY
  // ============================================================

  bool _matchesCategory(Note note) {
    if (_selectedCategory == 'All') {
      return true;
    }

    return note.category == _selectedCategory;
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  // ============================================================
  // CREATE MEMORY
  // ============================================================

  Future<void> _openNewMemory(Widget screen) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    if (!mounted) return;

    if (result is Note) {
      await _notesBox.add(result.toMap());
    }
  }

  // ============================================================
  // OPEN MEMORY
  // ============================================================

  Future<void> _openMemory(Note note, dynamic hiveKey) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteDetailScreen(
          note: note,
          onPinChanged: (updatedNote) async {
            await _notesBox.put(hiveKey, updatedNote.toMap());
          },
        ),
      ),
    );

    if (!mounted) return;

    if (result is MemoryDeleteResult) {
      await _notesBox.delete(hiveKey);
      return;
    }

    if (result is Note) {
      await _notesBox.put(hiveKey, result.toMap());
    }
  }

  // ============================================================
  // ACTION ICON
  // ============================================================

  Widget _actionIcon(ColorScheme colors, IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: colors.primary),
    );
  }

  // ============================================================
  // LONG PRESS ACTIONS
  // ============================================================

  Future<void> _showMemoryActions(Note note, dynamic hiveKey) async {
    final colors = Theme.of(context).colorScheme;

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // MEMORY HEADER
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                      child: Row(
                        children: [
                          _buildSmallPreview(
                            note,
                            width: 46,
                            height: 46,
                            radius: 14,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              note.heading,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // EDIT
                    ListTile(
                      leading: _actionIcon(colors, Icons.edit_rounded),
                      title: Text(
                        'Edit Memory',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        'Change name, content or date',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext, 'edit');
                      },
                    ),

                    // CATEGORY
                    ListTile(
                      leading: _actionIcon(colors, Icons.folder_rounded),
                      title: Text(
                        'Change Category',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        note.category,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext, 'category');
                      },
                    ),

                    // PIN
                    ListTile(
                      leading: _actionIcon(
                        colors,
                        note.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                      ),
                      title: Text(
                        note.isPinned ? 'Unpin Memory' : 'Pin Memory',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        note.isPinned
                            ? 'Remove from pinned memories'
                            : 'Keep this memory at the top',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext, 'pin');
                      },
                    ),

                    // FAVORITE
                    ListTile(
                      leading: _actionIcon(
                        colors,
                        note.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                      title: Text(
                        note.isFavorite
                            ? 'Remove Favorite'
                            : 'Add to Favorites',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        note.isFavorite
                            ? 'Remove this memory from favorites'
                            : 'Save this memory as a favorite',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext, 'favorite');
                      },
                    ),

                    // DELETE
                    ListTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.red,
                        ),
                      ),
                      title: const Text(
                        'Delete Memory',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                      subtitle: Text(
                        'Permanently remove this memory',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext, 'delete');
                      },
                    ),

                    const SizedBox(height: 4),

                    ListTile(
                      leading: const Icon(Icons.close_rounded),
                      title: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext, 'cancel');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) {
      return;
    }

    if (action == 'edit') {
      await _openMemory(note, hiveKey);
      return;
    }

    if (action == 'pin') {
      await _togglePin(note, hiveKey);
      return;
    }

    if (action == 'favorite') {
      await _toggleFavorite(note, hiveKey);
      return;
    }

    if (action == 'category') {
      await _changeCategory(note, hiveKey);
      return;
    }

    if (action == 'delete') {
      await _confirmDelete(note, hiveKey);
    }
  }

  // ============================================================
  // CATEGORY CHANGE
  // ============================================================

  Future<void> _changeCategory(Note note, dynamic hiveKey) async {
    final colors = Theme.of(context).colorScheme;

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Choose Category',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Move this memory to a category',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                ..._categories
                    .where((category) => category != 'All')
                    .map(
                      (category) => ListTile(
                        leading: Icon(
                          category == note.category
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: colors.primary,
                        ),
                        title: Text(category),
                        trailing: _categoryIcon(category),
                        onTap: () {
                          Navigator.pop(sheetContext, category);
                        },
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selected == null) {
      return;
    }

    final updatedNote = Note(
      heading: note.heading,
      type: note.type,
      bodyText: note.bodyText,
      tableData: note.tableData,
      imagePath: note.imagePath,
      caption: note.caption,
      checklistItems: note.checklistItems,
      createdAt: note.createdAt,
      isPinned: note.isPinned,
      category: selected,
      isFavorite: note.isFavorite,
    );

    await _notesBox.put(hiveKey, updatedNote.toMap());
  }

  Icon _categoryIcon(String category) {
    switch (category) {
      case 'Work':
        return const Icon(Icons.work_outline_rounded);

      case 'Study':
        return const Icon(Icons.school_outlined);

      case 'Important':
        return const Icon(Icons.star_outline_rounded);

      case 'Personal':
        return const Icon(Icons.person_outline_rounded);

      case 'Other':
      default:
        return const Icon(Icons.folder_open_rounded);
    }
  }

  IconData _categoryIconData(String category) {
    switch (category) {
      case 'Work':
        return Icons.work_outline_rounded;

      case 'Study':
        return Icons.school_outlined;

      case 'Important':
        return Icons.star_outline_rounded;

      case 'Personal':
        return Icons.person_outline_rounded;

      case 'Other':
        return Icons.folder_open_rounded;

      case 'All':
      default:
        return Icons.apps_rounded;
    }
  }

  // ============================================================
  // PIN
  // ============================================================

  Future<void> _togglePin(Note note, dynamic hiveKey) async {
    final updatedNote = Note(
      heading: note.heading,
      type: note.type,
      bodyText: note.bodyText,
      tableData: note.tableData,
      imagePath: note.imagePath,
      caption: note.caption,
      checklistItems: note.checklistItems,
      createdAt: note.createdAt,
      isPinned: !note.isPinned,
      category: note.category,
      isFavorite: note.isFavorite,
    );

    await _notesBox.put(hiveKey, updatedNote.toMap());
  }

  // ============================================================
  // FAVORITE
  // ============================================================

  Future<void> _toggleFavorite(Note note, dynamic hiveKey) async {
    final updatedNote = Note(
      heading: note.heading,
      type: note.type,
      bodyText: note.bodyText,
      tableData: note.tableData,
      imagePath: note.imagePath,
      caption: note.caption,
      checklistItems: note.checklistItems,
      createdAt: note.createdAt,
      isPinned: note.isPinned,
      category: note.category,
      isFavorite: !note.isFavorite,
    );

    await _notesBox.put(hiveKey, updatedNote.toMap());
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<void> _confirmDelete(Note note, dynamic hiveKey) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete memory?'),
          content: Text('"${note.heading}" will be permanently deleted.'),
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

    await _notesBox.delete(hiveKey);

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Memory deleted')));
  }

  // ============================================================
  // ADD OPTIONS
  // ============================================================

  void _showAddOptions() {
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Create a Memory',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Choose how you want to remember it',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),

                _addOptionTile(
                  context,
                  label: 'Text Memory',
                  subtitle: 'Write something worth remembering',
                  icon: Icons.edit_note_rounded,
                  color: AppColors.textNote,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openNewMemory(const TextNoteScreen());
                  },
                ),

                const SizedBox(height: 8),

                _addOptionTile(
                  context,
                  label: 'Photo Memory',
                  subtitle: 'Keep a moment with a photo',
                  icon: Icons.photo_rounded,
                  color: AppColors.photoNote,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openNewMemory(const PhotoNoteScreen());
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _addOptionTile(
    BuildContext context, {
    required String label,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.black87, size: 27),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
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
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SETTINGS
  // ============================================================

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          fontScale: widget.fontScale,
          highContrast: widget.highContrast,
          onSettingsChanged: widget.onSettingsChanged,
        ),
      ),
    );
  }

  // ============================================================
  // PREVIEW TEXT
  // ============================================================

  String _previewText(Note note) {
    if (note.type == 'photo') {
      if (note.caption != null && note.caption!.trim().isNotEmpty) {
        return note.caption!;
      }

      return 'Photo memory';
    }

    if (note.bodyText != null && note.bodyText!.trim().isNotEmpty) {
      return note.bodyText!;
    }

    return 'Empty memory';
  }

  // ============================================================
  // PHOTO EXISTS
  // ============================================================

  bool _hasValidImage(Note note) {
    if (note.type != 'photo') {
      return false;
    }

    final path = note.imagePath;

    if (path == null || path.trim().isEmpty) {
      return false;
    }

    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  // ============================================================
  // PHOTO / TYPE PREVIEW
  // ============================================================

  Widget _buildSmallPreview(
    Note note, {
    double width = 48,
    double height = 48,
    double radius = 15,
  }) {
    final hasImage = _hasValidImage(note);

    if (hasImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: Image.file(
            File(note.imagePath!),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildTypeIcon(
                note,
                width: width,
                height: height,
                radius: radius,
              );
            },
          ),
        ),
      );
    }

    return _buildTypeIcon(note, width: width, height: height, radius: radius);
  }

  Widget _buildTypeIcon(
    Note note, {
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.forType(note.type),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        AppColors.iconForType(note.type),
        color: Colors.black87,
        size: width * 0.48,
      ),
    );
  }

  // ============================================================
  // TYPE LABEL
  // ============================================================

  String _memoryTypeLabel(Note note) {
    if (note.type == 'photo') {
      return 'Photo Memory';
    }

    return 'Text Memory';
  }

  // ============================================================
  // DATE
  // ============================================================

  String _formatDate(DateTime date) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final memoryDay = DateTime(date.year, date.month, date.day);

    final difference = today.difference(memoryDay).inDays;

    if (difference == 0) {
      return 'Today • ${_formatTime(date)}';
    }

    if (difference == 1) {
      return 'Yesterday • ${_formatTime(date)}';
    }

    return '${date.day}/${date.month}/${date.year} • '
        '${_formatTime(date)}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;

    final minute = date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  // ============================================================
  // SEARCH HEADER
  // ============================================================

  Widget _buildSearchHeader() {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close search',
            onPressed: _stopSearch,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (_) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: 'Search memories...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NORMAL HEADER
  // ============================================================

  Widget _buildNormalHeader() {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Memoir',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your moments, remembered.',
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: _startSearch,
            icon: Icon(Icons.search_rounded, color: colors.onSurface),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: _openSettings,
            icon: Icon(Icons.settings_rounded, color: colors.onSurface),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CATEGORY BAR
  // ============================================================

  Widget _buildCategoryBar() {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 58,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];

          final selected = category == _selectedCategory;

          return ChoiceChip(
            selected: selected,
            label: Text(category),
            avatar: Icon(
              _categoryIconData(category),
              size: 17,
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
            selectedColor: colors.primary,
            backgroundColor: colors.surfaceContainerHighest.withValues(
              alpha: 0.55,
            ),
            labelStyle: TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? colors.onPrimary : colors.onSurface,
            ),
            side: BorderSide.none,
            onSelected: (_) {
              _selectCategory(category);
            },
          );
        },
      ),
    );
  }

  // ============================================================
  // NO SEARCH RESULTS
  // ============================================================

  Widget _buildNoSearchResults() {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              'No memories found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try searching with a different word.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 40,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No memories yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap + to keep your first moment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required int count,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: colors.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MEMORY CARD
  // ============================================================

  Widget _buildMemoryCard({
    required Note note,
    required dynamic hiveKey,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    return Dismissible(
      key: ValueKey(hiveKey.toString()),
      direction: DismissDirection.endToStart,

      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  title: const Text('Delete memory?'),
                  content: const Text(
                    'This memory will be permanently deleted.',
                  ),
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
            ) ??
            false;
      },

      onDismissed: (_) {
        _notesBox.delete(hiveKey);
      },

      background: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.only(right: 22),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),

      child: GestureDetector(
        onTap: () {
          _openMemory(note, hiveKey);
        },
        onLongPress: () {
          _showMemoryActions(note, hiveKey);
        },

        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outline.withValues(alpha: 0.08)),
            boxShadow: [
              if (theme.brightness == Brightness.light)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =================================================
              // PHOTO / ICON PREVIEW
              // =================================================
              _buildSmallPreview(note, width: 72, height: 72, radius: 17),

              const SizedBox(width: 14),

              // =================================================
              // CONTENT
              // =================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.heading,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          ),
                        ),

                        if (note.isFavorite)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: Colors.red,
                            ),
                          ),

                        if (note.isPinned)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(
                              Icons.push_pin_rounded,
                              size: 16,
                              color: colors.primary,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      _previewText(note),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Row(
                      children: [
                        Icon(
                          note.type == 'photo'
                              ? Icons.photo_rounded
                              : Icons.edit_note_rounded,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          _memoryTypeLabel(note),
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Icon(
                          _categoryIconData(note.category),
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            note.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _formatDate(note.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _isSearching ? _buildSearchHeader() : _buildNormalHeader(),

            if (!_isSearching) _buildCategoryBar(),

            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _notesBox.listenable(),

                builder: (context, Box box, _) {
                  if (box.isEmpty) {
                    return _buildEmptyState();
                  }

                  final List<MapEntry<dynamic, Note>> filtered = [];

                  for (int i = 0; i < box.length; i++) {
                    final key = box.keyAt(i);

                    final raw = box.getAt(i);

                    if (raw == null) {
                      continue;
                    }

                    final note = Note.fromMap(raw);

                    if (_matchesSearch(note) && _matchesCategory(note)) {
                      filtered.add(MapEntry(key, note));
                    }
                  }

                  if (filtered.isEmpty) {
                    if (_searchQuery.isNotEmpty) {
                      return _buildNoSearchResults();
                    }

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _categoryIconData(_selectedCategory),
                              size: 48,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No $_selectedCategory memories',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Create a memory or choose another category.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // NEWEST FIRST
                  filtered.sort(
                    (a, b) => b.value.createdAt.compareTo(a.value.createdAt),
                  );

                  // PINNED
                  final pinned = filtered
                      .where((entry) => entry.value.isPinned)
                      .toList();

                  // RECENT
                  final recent = filtered
                      .where((entry) => !entry.value.isPinned)
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        _buildSectionHeader(
                          title: 'Pinned',
                          icon: Icons.push_pin_rounded,
                          count: pinned.length,
                        ),

                        ...pinned.map(
                          (entry) => _buildMemoryCard(
                            note: entry.value,
                            hiveKey: entry.key,
                            theme: theme,
                            colors: colors,
                          ),
                        ),

                        if (recent.isNotEmpty) const SizedBox(height: 10),
                      ],

                      if (recent.isNotEmpty) ...[
                        _buildSectionHeader(
                          title: 'Recent Memories',
                          icon: Icons.history_rounded,
                          count: recent.length,
                        ),

                        ...recent.map(
                          (entry) => _buildMemoryCard(
                            note: entry.value,
                            hiveKey: entry.key,
                            theme: theme,
                            colors: colors,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ==========================================================
      // ADD BUTTON
      // ==========================================================
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddOptions,
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}
