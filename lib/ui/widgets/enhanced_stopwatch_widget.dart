import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A beautifully animated stopwatch widget with visual effects
class EnhancedStopwatchWidget extends StatefulWidget {
  final Duration initialTime;
  final bool isRunning;
  final VoidCallback? onTick;

  const EnhancedStopwatchWidget({
    super.key,
    this.initialTime = Duration.zero,
    this.isRunning = false,
    this.onTick,
  });

  @override
  State<EnhancedStopwatchWidget> createState() =>
      _EnhancedStopwatchWidgetState();
}

class _EnhancedStopwatchWidgetState extends State<EnhancedStopwatchWidget>
    with TickerProviderStateMixin {
  late Duration _elapsedTime;
  late bool _isRunning;
  Timer? _timer;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AnimationController _digitController;
  late final Animation<double> _digitScaleAnimation;

  @override
  void initState() {
    super.initState();
    _elapsedTime = widget.initialTime;
    _isRunning = widget.isRunning;

    // Initialize pulse animation for heartbeat effect
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Initialize digit animation
    _digitController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _digitScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _digitController, curve: Curves.easeOut));

    // Start pulsing when running
    if (_isRunning) {
      _pulseController.repeat(reverse: true);
    }

    _startTimer();
  }

  @override
  void didUpdateWidget(covariant EnhancedStopwatchWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle running state changes
    if (oldWidget.isRunning != widget.isRunning) {
      _isRunning = widget.isRunning;

      if (_isRunning) {
        _pulseController.repeat(reverse: true);
        _startTimer();
      } else {
        _pulseController.stop();
        _timer?.cancel();
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (_isRunning) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _elapsedTime += const Duration(seconds: 1);

          // Trigger digit animation on each tick
          _digitController.forward().then((_) {
            _digitController.reverse();
          });
        });

        if (widget.onTick != null) {
          widget.onTick!();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _digitController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = _formatDuration(_elapsedTime);

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _isRunning
                  ? Colors.blueGrey.shade900
                  : Colors.grey.shade800,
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
                AnimatedBuilder(
                  animation: _digitController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _digitScaleAnimation.value,
                      child: Text(
                        formattedTime,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _isRunning
                              ? Colors.white
                              : Colors.grey.shade400,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A circular progress timer with animated segments
class CircularProgressTimer extends StatefulWidget {
  final Duration totalTime;
  final Duration currentTime;
  final Color? color;
  final double strokeWidth;
  final VoidCallback? onComplete;

  const CircularProgressTimer({
    super.key,
    required this.totalTime,
    required this.currentTime,
    this.color,
    this.strokeWidth = 8.0,
    this.onComplete,
  });

  @override
  State<CircularProgressTimer> createState() => _CircularProgressTimerState();
}

class _CircularProgressTimerState extends State<CircularProgressTimer>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progressAnimation;
  late final Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(duration: widget.totalTime, vsync: this);

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _colorAnimation =
        ColorTween(begin: widget.color ?? Colors.blue, end: Colors.red).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.8, 1.0, curve: Curves.easeInOut),
          ),
        );

    // Set initial value
    final progress =
        widget.currentTime.inMilliseconds / widget.totalTime.inMilliseconds;
    _controller.value = progress.clamp(0.0, 1.0);
  }

  @override
  void didUpdateWidget(covariant CircularProgressTimer oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update animation when time changes
    if (oldWidget.currentTime != widget.currentTime) {
      final progress =
          widget.currentTime.inMilliseconds / widget.totalTime.inMilliseconds;
      _controller.animateTo(progress.clamp(0.0, 1.0));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _colorAnimation]),
      builder: (context, child) {
        return CustomPaint(
          painter: _CircularProgressPainter(
            progress: _progressAnimation.value,
            color: _colorAnimation.value ?? Colors.blue,
            strokeWidth: widget.strokeWidth,
          ),
          size: const Size(100, 100),
        );
      },
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - strokeWidth / 2;

    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw background circle
    final backgroundPaint = Paint()
      ..strokeWidth = strokeWidth
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw progress arc
    final startAngle = -math.pi / 2; // Start from top
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
