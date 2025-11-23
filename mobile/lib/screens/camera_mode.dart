import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:video_player/video_player.dart';

class CameraModeScreen extends StatefulWidget {
  final String language;
  const CameraModeScreen({super.key, required this.language});

  @override
  State<CameraModeScreen> createState() => _CameraModeScreenState();
}

class _CameraModeScreenState extends State<CameraModeScreen> {
  late VideoPlayerController _controller;
  String _prediction = 'Press play to start the demo';
  final FlutterTts _tts = FlutterTts();
  bool _isPlaying = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _tts.setLanguage(widget.language);
    _controller = VideoPlayerController.asset('assets/demo_video.mp4');
    await _controller.initialize();
    _controller.setLooping(true);
    if (mounted) {
      setState(() {});
    }
  }

  void _togglePlayback() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _timer?.cancel();
        _isPlaying = false;
        _prediction = 'Video paused';
      } else {
        _controller.play();
        _isPlaying = true;
        _prediction = 'Playing demo...';
        _startWordDetection();
      }
    });
  }

  void _startWordDetection() {
    // Simulate word detection based on video time
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!_controller.value.isPlaying) {
        timer.cancel();
        return;
      }
      
      final position = _controller.value.position.inMilliseconds;
      String word = '';
      
      // Based on the WORD_SEQUENCE in vid.py: I (0-2s), WANT (2-4s), COFFEE (4-6s)
      if (position < 2000) {
        word = 'I';
      } else if (position < 4000) {
        word = 'WANT';
      } else if (position < 6000) {
        word = 'COFFEE';
      }
      
      if (word.isNotEmpty && word != _prediction) {
        setState(() {
          _prediction = word;
        });
        _tts.speak(_prediction);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign to Speech'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          _controller.value.isInitialized && _isPlaying
              ? Center(
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                )
              : Container(
                  color: Colors.black,
                  child: Center(
                    child: _controller.value.isInitialized
                        ? const Text(
                            'Press play to start',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          )
                        : const CircularProgressIndicator(),
                  ),
                ),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _prediction,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
            const SizedBox(height: 20),
            FloatingActionButton.large(
              onPressed: _togglePlayback,
              backgroundColor: _isPlaying ? Colors.red : Colors.green,
              child: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 36,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
