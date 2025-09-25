import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class CalmNowScreen extends StatefulWidget {
  const CalmNowScreen({Key? key}) : super(key: key);

  @override
  State<CalmNowScreen> createState() => _CalmNowScreenState();
}

class _CalmNowScreenState extends State<CalmNowScreen> {
  final AudioPlayer _player = AudioPlayer();
  Timer? _timer;

  static const int _totalSeconds = 300; // 5 minutes
  int _secondsRemaining = _totalSeconds;

  bool _isPlaying = false;
  bool _isPaused = false;

  @override
  void dispose() {
    _stopSession();
    _player.dispose();
    super.dispose();
  }

  String get _instruction {
    final elapsed = _totalSeconds - _secondsRemaining;
    return (elapsed % 20) < 10 ? 'Breathe In…' : 'Breathe Out…';
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _startSession() async {
    debugPrint('Start pressed');
    if (_isPlaying) return;

    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      // NOTE: omit the "assets/" prefix here
      await _player.play(AssetSource('audio/calm.mp3'), volume: 0.8);
      debugPrint('Audio started');
    } catch (e) {
      debugPrint('Audio play error: $e');
    }

    _timer?.cancel();
    setState(() {
      _secondsRemaining = _totalSeconds;
      _isPlaying = true;
      _isPaused = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _stopSession();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Session complete!')));
      }
    });
  }

  Future<void> _pauseSession() async {
    debugPrint('Pause pressed');
    if (!_isPlaying || _isPaused) return;
    await _player.pause();
    _timer?.cancel();
    setState(() => _isPaused = true);
  }

  Future<void> _resumeSession() async {
    debugPrint('Resume pressed');
    if (!_isPlaying || !_isPaused) return;
    await _player.resume();
    setState(() => _isPaused = false);

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _stopSession();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Session complete!')));
      }
    });
  }

  Future<void> _stopSession() async {
    debugPrint('Stop pressed');
    _timer?.cancel();
    await _player.stop();
    setState(() {
      _isPlaying = false;
      _isPaused = false;
      _secondsRemaining = _totalSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/bre.png', fit: BoxFit.cover),
        Container(color: Colors.black54),
        SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _instruction,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _formatTime(_secondsRemaining),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 60,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 32),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _isPlaying ? null : _startSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white70,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Start'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: !_isPlaying
                        ? null
                        : (_isPaused ? _resumeSession : _pauseSession),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white70,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: Text(_isPaused ? 'Resume' : 'Pause'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _isPlaying ? _stopSession : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white70,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Stop'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ]),
    );
  }
}