import 'dart:async';
import 'package:flutter/material.dart';

/// Enhanced stopwatch widget with visual effects for the game board
class EnhancedStopwatchWidget extends StatefulWidget {
  final VoidCallback? onTick;

  const EnhancedStopwatchWidget({super.key, this.onTick});

  @override
  State<EnhancedStopwatchWidget> createState() =>
      _EnhancedStopwatchWidgetState();
}

class _EnhancedStopwatchWidgetState extends State<EnhancedStopwatchWidget> {
  Duration _elapsedTime = Duration.zero;
  bool _isRunning = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedTime += const Duration(seconds: 1);
      });

      if (widget.onTick != null) {
        widget.onTick!();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void toggleTimer() {
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void resetTimer() {
    setState(() {
      _elapsedTime = Duration.zero;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _isRunning ? Colors.blueGrey.shade900 : Colors.grey.shade800,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _isRunning
                ? Colors.blue.withValues(alpha: 0.3)
                : Colors.transparent,
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isRunning ? Icons.timer : Icons.timer_off,
            color: _isRunning ? Colors.blueAccent : Colors.grey,
            size: 24,
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(_elapsedTime),
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _isRunning ? Colors.white : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}
