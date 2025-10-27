import 'package:flutter/material.dart';

/// Animated score display with visual effects for better user engagement
class AnimatedScoreDisplay extends StatefulWidget {
  final int score;
  final Duration duration;
  final TextStyle? style;
  final Color? highlightColor;
  final bool animateOnChange;

  const AnimatedScoreDisplay({
    super.key,
    required this.score,
    this.duration = const Duration(milliseconds: 500),
    this.style,
    this.highlightColor,
    this.animateOnChange = true,
  });

  @override
  State<AnimatedScoreDisplay> createState() => _AnimatedScoreDisplayState();
}

class _AnimatedScoreDisplayState extends State<AnimatedScoreDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<Color?> _colorAnimation;
  int? _previousScore;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _colorAnimation = ColorTween(
      begin: widget.highlightColor ?? Colors.white,
      end: widget.highlightColor ?? Colors.white,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _previousScore = widget.score;
  }

  @override
  void didUpdateWidget(covariant AnimatedScoreDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Animate when score changes
    if (oldWidget.score != widget.score && widget.animateOnChange) {
      _previousScore = oldWidget.score;
      _controller.forward().then((_) {
        _controller.reverse();
      });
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
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Text(
            widget.score.toString(),
            style:
                widget.style?.copyWith(color: _colorAnimation.value) ??
                const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
          ),
        );
      },
    );
  }
}

/// Animated score change indicator that shows the difference when score changes
class ScoreChangeIndicator extends StatefulWidget {
  final int previousScore;
  final int newScore;
  final Duration duration;
  final TextStyle? style;
  final VoidCallback? onAnimationComplete;

  const ScoreChangeIndicator({
    super.key,
    required this.previousScore,
    required this.newScore,
    this.duration = const Duration(milliseconds: 1500),
    this.style,
    this.onAnimationComplete,
  });

  @override
  State<ScoreChangeIndicator> createState() => _ScoreChangeIndicatorState();
}

class _ScoreChangeIndicatorState extends State<ScoreChangeIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _positionAnimation;
  late final Animation<double> _opacityAnimation;
  bool _shouldShow = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _positionAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -100),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    // Only show if there's a score change
    if (widget.previousScore != widget.newScore) {
      _shouldShow = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.forward().then((_) {
          if (widget.onAnimationComplete != null) {
            widget.onAnimationComplete!();
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldShow || widget.previousScore == widget.newScore) {
      return const SizedBox.shrink();
    }

    final scoreDifference = widget.newScore - widget.previousScore;
    final isPositive = scoreDifference > 0;
    final displayText = isPositive ? '+$scoreDifference' : '$scoreDifference';

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          top: 0,
          right: 0,
          child: Transform.translate(
            offset: _positionAnimation.value,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (isPositive ? Colors.green : Colors.red)
                          .withValues(alpha: 0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  displayText,
                  style:
                      widget.style ??
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Animated countdown timer with visual effects
class AnimatedCountdownTimer extends StatefulWidget {
  final int seconds;
  final VoidCallback? onComplete;
  final Color? color;

  const AnimatedCountdownTimer({
    super.key,
    required this.seconds,
    this.onComplete,
    this.color,
  });

  @override
  State<AnimatedCountdownTimer> createState() => _AnimatedCountdownTimerState();
}

class _AnimatedCountdownTimerState extends State<AnimatedCountdownTimer>
    with TickerProviderStateMixin {
  late int _remainingSeconds;
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<Color?> _colorAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.seconds;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _colorAnimation = ColorTween(
      begin: widget.color ?? Colors.white,
      end: Colors.red,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingSeconds--;

        // Trigger animation on each tick
        _controller.forward().then((_) {
          _controller.reverse();
        });

        // Change color when time is running low
        if (_remainingSeconds <= 5) {
          // This will be handled by the color animation
        }

        if (_remainingSeconds <= 0) {
          _timer?.cancel();
          if (widget.onComplete != null) {
            widget.onComplete!();
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRunningLow = _remainingSeconds <= 5;
    final textColor = isRunningLow
        ? Colors.red
        : (widget.color ?? Colors.white);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Text(
            '$_remainingSeconds',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: isRunningLow ? _colorAnimation.value : textColor,
            ),
          ),
        );
      },
    );
  }
}
