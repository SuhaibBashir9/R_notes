import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/note.dart';
import '../utils/colors.dart';

class NewNoteScreen extends StatefulWidget {
  const NewNoteScreen({super.key});

  @override
  State<NewNoteScreen> createState() => _NewNoteScreenState();
}

class _NewNoteScreenState extends State<NewNoteScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool _finishing = false;
  bool _starting = false;

  // This is NEVER replaced.
  // Every completed speech session is appended here.
  String _completeTranscript = '';

  // Text from the current speech session only.
  String _currentSession = '';

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
  }

  Future<void> _initializeSpeech() async {
    final available = await _speech.initialize(
      onStatus: _onStatus,
      onError: (error) {
        debugPrint('Speech error: $error');

        if (!_finishing && _isListening) {
          _saveCurrentSession();
          _restartListening();
        }
      },
    );

    if (!available || !mounted) {
      return;
    }

    setState(() {
      _isListening = true;
    });

    _startListening();
  }

  void _onStatus(String status) {
    debugPrint('Speech status: $status');

    if (status == 'done' && _isListening && !_finishing) {
      // IMPORTANT:
      // Save the old session BEFORE starting another one.
      _saveCurrentSession();

      _restartListening();
    }
  }

  Future<void> _restartListening() async {
    if (_starting || _finishing || !_isListening) {
      return;
    }

    _starting = true;

    // Make absolutely sure the previous session has stopped.
    await _speech.stop();

    if (!mounted || _finishing || !_isListening) {
      _starting = false;
      return;
    }

    // The new session starts with EMPTY current text.
    //
    // We do NOT touch _completeTranscript.
    _currentSession = '';

    _starting = false;

    _startListening();
  }

  void _startListening() {
    if (_finishing || !_isListening || _starting) {
      return;
    }

    debugPrint('Starting new recognition session');

    _speech.listen(
      onResult: (result) {
        if (!mounted || _finishing) {
          return;
        }

        setState(() {
          // recognizedWords represents the CURRENT session.
          // It is NOT assigned to the complete transcript.
          _currentSession = result.recognizedWords;
        });

        debugPrint('CURRENT SESSION: $_currentSession');
      },

      listenFor: const Duration(minutes: 5),

      // Silence ends this recognition session.
      pauseFor: const Duration(seconds: 4),

      partialResults: true,

      listenMode: stt.ListenMode.dictation,
    );
  }

  void _saveCurrentSession() {
    final text = _currentSession.trim();

    if (text.isEmpty) {
      return;
    }

    debugPrint('SAVING SESSION: $text');

    if (_completeTranscript.trim().isEmpty) {
      _completeTranscript = text;
    } else {
      _completeTranscript = '${_completeTranscript.trim()} ${text.trim()}';
    }

    // Current session has now been permanently added.
    _currentSession = '';

    debugPrint('COMPLETE TRANSCRIPT: $_completeTranscript');

    if (mounted) {
      setState(() {});
    }
  }

  String get _displayTranscript {
    final complete = _completeTranscript.trim();
    final current = _currentSession.trim();

    if (complete.isEmpty) {
      return current;
    }

    if (current.isEmpty) {
      return complete;
    }

    return '$complete $current';
  }

  Future<void> _finish() async {
    if (_finishing) {
      return;
    }

    _finishing = true;

    setState(() {
      _isListening = false;
    });

    // Stop recognition first.
    await _speech.stop();

    // Save the final active session.
    _saveCurrentSession();

    final heading = await _askHeading();

    if (heading == null || !mounted) {
      return;
    }

    Navigator.pop(
      context,
      Note(
        heading: heading.trim().isEmpty ? 'Voice Note' : heading.trim(),
        type: 'text',
        bodyText: _completeTranscript.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _cancel() async {
    _finishing = true;

    setState(() {
      _isListening = false;
    });

    await _speech.stop();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<String?> _askHeading() {
    String heading = '';

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a heading'),

        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Grocery List'),
          onChanged: (value) {
            heading = value;
          },
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, heading);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('New Voice Note'),

        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,

        leading: IconButton(icon: const Icon(Icons.close), onPressed: _cancel),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,

                  child: Text(
                    _displayTranscript.isEmpty
                        ? 'Listening...'
                        : _displayTranscript,

                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.4,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Container(
              width: 90,
              height: 90,

              decoration: BoxDecoration(
                color: _isListening ? AppColors.accent : AppColors.primary,

                shape: BoxShape.circle,
              ),

              child: IconButton(
                icon: Icon(
                  _isListening ? Icons.check : Icons.mic,

                  color: Colors.white,
                  size: 36,
                ),

                onPressed: _finish,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              _isListening ? 'Listening...' : 'Processing...',

              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
