import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechModeScreen extends StatefulWidget {
  final String language;
  const SpeechModeScreen({super.key, required this.language});

  @override
  State<SpeechModeScreen> createState() => _SpeechModeScreenState();
}

class _SpeechModeScreenState extends State<SpeechModeScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _available = false;
  bool _listening = false;
  String _text = 'Press the microphone to start speaking';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == stt.SpeechToText.listeningStatus) {
          setState(() => _listening = true);
        } else {
          setState(() => _listening = false);
        }
      },
      onError: (error) => print('Error: $error'),
    );
    if (mounted) {
      setState(() => _available = available);
    }
  }

  void _toggleListening() {
    if (_listening) {
      _speech.stop();
    } else {
      if (_available) {
        _speech.listen(
          localeId: widget.language,
          onResult: (result) {
            if (result.hasConfidenceRating && result.confidence > 0) {
              setState(() => _text = result.recognizedWords);
            }
          },
        );
      }
    }
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _text.split(RegExp(r"\s+"));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speech to Sign'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.purple.shade200, Colors.blue.shade200],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: words.isEmpty || _text.isEmpty
                        ? [
                            const Text("Your words will appear here",
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white))
                          ]
                        : words.map((w) => _signPlaceholder(w)).toList(),
                  ),
                ),
              ),
            ),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _listening ? "Listening..." : _text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
          const SizedBox(height: 20),
          FloatingActionButton.large(
            onPressed: _toggleListening,
            backgroundColor: _listening ? Colors.red : Colors.blue,
            child: Icon(
              _listening ? Icons.mic_off : Icons.mic,
              color: Colors.white,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _signPlaceholder(String word) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sign_language_outlined,
              size: 36, color: Colors.blue),
          const SizedBox(height: 8),
          Text(word,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
