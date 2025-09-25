import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

// Import your HomeScreen
import 'package:tracks/SCREENS/home.dart';

class FocusModeScreen extends StatefulWidget {
  const FocusModeScreen({Key? key}) : super(key: key);

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _countdownTimer;
  Timer? _quoteTimer;

  int _totalSeconds = 0;
  int _secondsRemaining = 0;
  bool _isRunning = false;
  bool _isPaused = false;

  final List<String> _quotes = [
    'Believe you can and you’re halfway there.',
    'The expert in anything was once a beginner.',
    'Don’t watch the clock; do what it does. Keep going.',
    'Success is the sum of small efforts repeated daily.',
    'Your limitation—It’s only your imagination.',
    'Push yourself, because no one else is going to do it for you.',
    'Great things never come from comfort zones.',
    'Dream it. Wish it. Do it.',
    'Stay positive, work hard, make it happen.',
    'The harder you work for something, the greater you’ll feel when you achieve it.',
  ];
  int _quoteIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _askDuration());
  }

  @override
  void dispose() {
    _stopSession();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _askDuration() async {
    int minutes = 25;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose Study Duration'),
        content: StatefulBuilder(
          builder: (ctx2, setState) => DropdownButton<int>(
            value: minutes,
            isExpanded: true,
            items: [15, 20, 25, 30, 45, 60]
                .map((m) => DropdownMenuItem(value: m, child: Text('$m minutes')))
                .toList(),
            onChanged: (m) {
              if (m != null) setState(() => minutes = m);
            },
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _startSession(minutes * 60);
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  String get _timeDisplay {
    final m = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _startSession(int seconds) async {
    if (_isRunning) return;
    _totalSeconds = seconds;
    _secondsRemaining = seconds;
    _isRunning = true;
    _isPaused = false;
    _quoteIndex = 0;

    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('audio/calm.mp3'), volume: 0.6);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _finishSession();
      }
    });

    _quoteTimer = Timer.periodic(const Duration(minutes: 5), (t) {
      setState(() => _quoteIndex = (_quoteIndex + 1) % _quotes.length);
    });

    setState(() {});
  }

  void _pauseOrResume() {
    if (!_isRunning) return;
    if (_isPaused) {
      _audioPlayer.resume();
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_secondsRemaining > 0) setState(() => _secondsRemaining--);
        else _finishSession();
      });
      _quoteTimer = Timer.periodic(const Duration(minutes: 5), (t) {
        setState(() => _quoteIndex = (_quoteIndex + 1) % _quotes.length);
      });
    } else {
      _audioPlayer.pause();
      _countdownTimer?.cancel();
      _quoteTimer?.cancel();
    }
    setState(() => _isPaused = !_isPaused);
  }

  void _finishSession() {
    _stopSession();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Great job! Study session complete.')),
    );
    // Navigate back to Home
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _stopSession() {
    _countdownTimer?.cancel();
    _quoteTimer?.cancel();
    _audioPlayer.stop();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _secondsRemaining = 0;
      _totalSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          ),
        ),
      ),
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/study.png', fit: BoxFit.cover),
        Container(color: Colors.black45),
        SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _timeDisplay,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (_isRunning)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _quotes[_quoteIndex],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 24,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              if (_isRunning)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _pauseOrResume,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white70,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(_isPaused ? 'Resume' : 'Pause'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        _stopSession();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white70,
                        foregroundColor: Colors.black,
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