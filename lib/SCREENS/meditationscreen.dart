import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';


class MeditationScreen extends StatefulWidget {
  const MeditationScreen({Key? key}) : super(key: key);

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _timer;
  int _totalSeconds = 0;
  int _secondsRemaining = 0;
  bool _isRunning = false;
  bool _isPaused = false;

  late AnimationController _animController;
  late Animation<Color?> _colorAnim;

  @override
  void initState() {
    super.initState();

    // Animated gradient controller
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _colorAnim = ColorTween(
      begin: Colors.deepPurple.shade700,
      end: Colors.teal.shade700,
    ).animate(_animController);

    // Start by asking the user for duration
    WidgetsBinding.instance.addPostFrameCallback((_) => _askDuration());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _askDuration() async {
    int selectedMinutes = 5;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose Session Length'),
        content: StatefulBuilder(
          builder: (ctx, setState) {
            return DropdownButton<int>(
              value: selectedMinutes,
              isExpanded: true,
              items: List.generate(30, (i) => i + 1)
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text('$m minute${m > 1 ? 's' : ''}'),
                      ))
                  .toList(),
              onChanged: (m) {
                if (m != null) setState(() => selectedMinutes = m);
              },
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _totalSeconds = selectedMinutes * 60;
              Navigator.pop(ctx);
              _askPose();
            },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  Future<void> _askPose() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Get Comfortable'),
        content: const Text(
          'Sit with a straight back,\n'
          'hands on your knees, eyes closed.\n\n'
          'Press Continue when ready.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _startSession();
            },
            child: const Text('Continue'),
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

  String get _instruction {
    final elapsed = _totalSeconds - _secondsRemaining;
    return (elapsed % 20) < 10 ? 'Breathe In…' : 'Breathe Out…';
  }

  Future<void> _startSession() async {
    if (_isRunning) return;

    _secondsRemaining = _totalSeconds;
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('audio/med.mp3'), volume: 0.7);

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _stopSession();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session complete!')),
        );
      }
    });
  }

  Future<void> _pauseSession() async {
    if (!_isRunning || _isPaused) return;
    await _audioPlayer.pause();
    _timer?.cancel();
    setState(() => _isPaused = true);
  }

  Future<void> _resumeSession() async {
    if (!_isRunning || !_isPaused) return;
    await _audioPlayer.resume();
    setState(() => _isPaused = false);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _stopSession();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session complete!')),
        );
      }
    });
  }

  Future<void> _stopSession() async {
    // Cancel timer and audio
    _timer?.cancel();
    await _audioPlayer.stop();

    // Pop back to HomeScreen
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnim,
      builder: (context, child) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              Image.asset(
                'assets/sun.jpg',
                fit: BoxFit.cover,
              ),

              // Semi-transparent overlay
              Container(color: Colors.black45),

              // Animated gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _colorAnim.value!,
                      _colorAnim.value!.withOpacity(0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              // Bokeh effect
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _BokehPainter()),
                ),
              ),

              // Timer & controls
              SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isRunning)
                      SizedBox(
                        width: 180,
                        height: 180,
                        child: CircularProgressIndicator(
                          value: _secondsRemaining / _totalSeconds,
                          strokeWidth: 10,
                          color: Colors.white70,
                          backgroundColor: Colors.white24,
                        ),
                      ),

                    const SizedBox(height: 20),
                    Text(
                      _isRunning ? _timeDisplay : '--:--',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),
                    if (_isRunning)
                      Text(
                        _instruction,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 24,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                    const SizedBox(height: 30),
                    if (_isRunning)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed:
                                _isPaused ? _resumeSession : _pauseSession,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white70,
                              foregroundColor: Colors.black,
                            ),
                            child:
                                Text(_isPaused ? 'Resume' : 'Pause'),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: _stopSession,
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
            ],
          ),
        );
      },
    );
  }
}

/// Draws soft white circles for a dreamy bokeh effect
class _BokehPainter extends CustomPainter {
  final circles = List.generate(
    15,
    (i) => Offset(50.0 + (i * 30) % 300, 100.0 + (i * 20) % 500),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white24;
    for (var c in circles) {
      canvas.drawCircle(c, 30, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}