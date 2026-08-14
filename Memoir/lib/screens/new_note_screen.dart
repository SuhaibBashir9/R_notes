import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/note.dart';

class NewNoteScreen extends StatefulWidget {
  const NewNoteScreen({super.key});

  @override
  State<NewNoteScreen> createState() => _NewNoteScreenState();
}

class _NewNoteScreenState extends State<NewNoteScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool _finishing = false;
  bool _restarting = false;

  String _transcript = '';
  String _baseTranscript = '';

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  Future<void> _startListening() async {
    final available = await _speech.initialize(
      onStatus: _handleStatus,
      onError: _handleError,
    );

    if (!mounted) return;

    if (available) {
      setState(() {
        _isListening = true;
      });

      _listenSession();
    }
  }

  void _handleStatus(String status) {
    debugPrint('SPEECH STATUS: $status');

    if ((status == 'done' || status == 'notListening') &&
        _isListening &&
        !_finishing &&
        !_restarting) {
      _restartListening();
    }
  }

  void _handleError(dynamic error) {
    debugPrint('SPEECH ERROR: $error');

    if (_isListening && !_finishing && !_restarting) {
      _restartListening();
    }
  }

  Future<void> _restartListening() async {
    _restarting = true;

    _baseTranscript = _transcript;

    await Future.delayed(const Duration(milliseconds: 350));

    if (!_finishing && mounted) {
      _listenSession();
    }

    _restarting = false;
  }

  void _listenSession() {
    _speech.listen(
      onResult: (result) {
        if (!mounted) return;

        setState(() {
          _transcript = _baseTranscript.isEmpty
              ? result.recognizedWords
              : '$_baseTranscript '
                    '${result.recognizedWords}';
        });
      },
      listenFor: const Duration(seconds: 300),
      pauseFor: const Duration(seconds: 60),
      partialResults: true,
      listenMode: stt.ListenMode.dictation,
    );
  }

  Future<String?> _askMemoryName() {
    String memoryName = '';

    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          title: const Text(
            'Name your memory',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: TextField(
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Give this memory a name',
              hintStyle: TextStyle(color: colors.onSurfaceVariant),
            ),
            onChanged: (value) {
              memoryName = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, memoryName);
              },
              child: const Text('Save Memory'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _finish() async {
    _finishing = true;

    setState(() {
      _isListening = false;
    });

    await _speech.stop();

    final name = await _askMemoryName();

    if (name == null) return;
    if (!mounted) return;

    Navigator.pop(
      context,
      Note(
        heading: name.trim().isEmpty ? 'Untitled Memory' : name.trim(),
        type: 'text',
        bodyText: _transcript.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _cancel() async {
    _finishing = true;

    await _speech.stop();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Speak your memory',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _cancel,
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  _transcript.isEmpty ? 'Start speaking...' : _transcript,
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.4,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: _isListening
                    ? colors.primary
                    : colors.primary.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  _isListening ? Icons.check_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 36,
                ),
                onPressed: _finish,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              _isListening ? 'Tap to finish' : 'Processing...',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
