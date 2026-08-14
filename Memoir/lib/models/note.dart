class Note {
  final String heading;
  final String type;
  final String? bodyText;
  final List? tableData;
  final String? imagePath;
  final String? caption;
  final List<Map<String, dynamic>>? checklistItems;
  final DateTime createdAt;

  // Existing
  final bool isPinned;

  // Category
  final String category;

  // Favorite
  final bool isFavorite;

  Note({
    required this.heading,
    required this.type,
    this.bodyText,
    this.tableData,
    this.imagePath,
    this.caption,
    this.checklistItems,
    required this.createdAt,
    this.isPinned = false,
    this.category = 'Other',
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'heading': heading,
      'type': type,
      'bodyText': bodyText,
      'tableData': tableData,
      'imagePath': imagePath,
      'caption': caption,
      'checklistItems': checklistItems,
      'createdAt': createdAt.toIso8601String(),
      'isPinned': isPinned,
      'category': category,
      'isFavorite': isFavorite,
    };
  }

  factory Note.fromMap(Map<dynamic, dynamic> map) {
    List? table;

    if (map['tableData'] != null) {
      table = (map['tableData'] as List)
          .map<List<String>>(
            (row) => (row as List).map((e) => e.toString()).toList(),
          )
          .toList();
    }

    List<Map<String, dynamic>>? checklist;

    if (map['checklistItems'] != null) {
      checklist = (map['checklistItems'] as List)
          .map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return Note(
      heading: map['heading'] ?? '',
      type: map['type'] ?? 'text',
      bodyText: map['bodyText'],
      tableData: table,
      imagePath: map['imagePath'],
      caption: map['caption'],
      checklistItems: checklist,
      createdAt: DateTime.parse(map['createdAt']),
      isPinned: map['isPinned'] == true,
      category: map['category'] ?? 'Other',
      isFavorite: map['isFavorite'] == true,
    );
  }
}
