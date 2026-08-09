import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note.dart';
import '../utils/colors.dart';

class PhotoNoteScreen extends StatefulWidget {
  const PhotoNoteScreen({super.key});

  @override
  State<PhotoNoteScreen> createState() => _PhotoNoteScreenState();
}

class _PhotoNoteScreenState extends State<PhotoNoteScreen> {
  final _headingController = TextEditingController();
  final _captionController = TextEditingController();
  File? _image;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  void _save() {
    if (_image == null) return;
    Navigator.pop(
      context,
      Note(
        heading: _headingController.text.trim().isEmpty
            ? 'Untitled Photo'
            : _headingController.text.trim(),
        type: 'photo',
        imagePath: _image!.path,
        caption: _captionController.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Photo Note'),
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
            const SizedBox(height: 12),
            _image == null
                ? OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo),
                    label: const Text('Choose Photo'),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_image!, height: 200, fit: BoxFit.cover),
                  ),
            const SizedBox(height: 16),
            TextField(
              controller: _captionController,
              decoration: const InputDecoration(hintText: 'Caption (optional)'),
            ),
          ],
        ),
      ),
    );
  }
}
