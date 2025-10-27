import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Victory celebration animation with confetti and animated text
class VictoryCelebration extends StatefulWidget {
  final String winnerName;
  final int winnerScore;
  final VoidCallback onCelebrationComplete;

  const VictoryCelebration({
    super.key,
    required this.winnerName,
    required this.winnerScore,
    required this.onCelebrationComplete,
  });

  @override
  State<VictoryCelebration> createState() => _VictoryCelebrationState();
}

class _VictoryCelebrationState extends State<VictoryCelebration>
    with TickerProviderStateMixin {
  late final AnimationController _textController;
  late final Animation<double> _textScaleAnimation;
  late final Animation<double> _textOpacityAnimation;

  late final AnimationController _confettiController;
  late final Animation<double> _confettiOpacityAnimation;

  late final AnimationController _trophyController;
  late final Animation<double> _trophyScaleAnimation;
  late final Animation<double> _trophyRotationAnimation;

  @override
  void initState() {
    super.initState();

    // Text animation controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _textScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_textController);

    _textOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    // Confetti animation controller
    _confettiController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _confettiOpacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _confettiController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    // Trophy animation controller
    _trophyController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _trophyScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.elasticOut),
    );

    _trophyRotationAnimation = Tween<double>(begin: -0.5, end: 0.0).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.elasticOut),
    );

    // Start animations in sequence
    _startAnimations();
  }

  void _startAnimations() {
    // Start text animation first
    _textController.forward().then((_) {
      // Then start trophy animation
      _trophyController.forward().then((_) {
        // Finally start confetti animation
        _confettiController.forward().then((_) {
          // Notify that celebration is complete
          Future.delayed(const Duration(milliseconds: 500), () {
            widget.onCelebrationComplete();
          });
        });
      });
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _confettiController.dispose();
    _trophyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background overlay
        Container(color: Colors.black.withValues(alpha: 0.7)),

        // Confetti particles
        ...List.generate(
          50,
          (index) => _ConfettiParticle(
            animation: _confettiController,
            index: index,
            totalParticles: 50,
          ),
        ),

        // Main celebration content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Trophy animation
              AnimatedBuilder(
                animation: _trophyController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _trophyScaleAnimation.value,
                    child: Transform.rotate(
                      angle: _trophyRotationAnimation.value,
                      child: Icon(
                        Icons.emoji_events,
                        size: 100,
                        color: Colors.gold.shade700,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // Winner text with scale and opacity animation
              AnimatedBuilder(
                animation: _textController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _textOpacityAnimation.value,
                    child: Transform.scale(
                      scale: _textScaleAnimation.value,
                      child: Text(
                        '🏆 VICTORY 🏆',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Winner name
              AnimatedBuilder(
                animation: _textController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _textOpacityAnimation.value,
                    child: Transform.scale(
                      scale: _textScaleAnimation.value * 0.8,
                      child: Text(
                        widget.winnerName,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),

              // Winner score
              AnimatedBuilder(
                animation: _textController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _textOpacityAnimation.value,
                    child: Transform.scale(
                      scale: _textScaleAnimation.value * 0.7,
                      child: Text(
                        'with a score of ${widget.winnerScore}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.normal,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Individual confetti particle
class _ConfettiParticle extends StatefulWidget {
  final Animation<double> animation;
  final int index;
  final int totalParticles;

  const _ConfettiParticle({
    required this.animation,
    required this.index,
    required this.totalParticles,
  });

  @override
  State<_ConfettiParticle> createState() => _ConfettiParticleState();
}

class _ConfettiParticleState extends State<_ConfettiParticle> {
  late final Animation<double> _positionAnimation;
  late final Animation<double> _opacityAnimation;
  late final Animation<double> _rotationAnimation;

  final List<Color> _confettiColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();

    // Create staggered animations for each particle
    final staggerDelay = widget.index / widget.totalParticles;

    _positionAnimation =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).chain(CurveTween(curve: Curves.easeOut)),
            weight: 70,
          ),
          TweenSequenceItem(
            tween: Tween<double>(
              begin: 1.0,
              end: 1.2,
            ).chain(CurveTween(curve: Curves.easeIn)),
            weight: 30,
          ),
        ]).animate(
          CurvedAnimation(
            parent: widget.animation,
            curve: Interval(
              staggerDelay,
              (staggerDelay + 0.8).clamp(0.0, 1.0),
              curve: Curves.easeInOut,
            ),
          ),
        );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: widget.animation,
        curve: Interval(
          (staggerDelay + 0.5).clamp(0.0, 1.0),
          (staggerDelay + 1.0).clamp(0.0, 1.0),
          curve: Curves.easeOut,
        ),
      ),
    );

    _rotationAnimation =
        Tween<double>(
          begin: 0.0,
          end: math.pi * 4, // Four full rotations
        ).animate(
          CurvedAnimation(
            parent: widget.animation,
            curve: Interval(
              staggerDelay,
              (staggerDelay + 0.8).clamp(0.0, 1.0),
              curve: Curves.easeInOut,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final colorIndex = widget.index % _confettiColors.length;
    final color = _confettiColors[colorIndex];

    // Random starting positions
    final randomX = math.Random().nextDouble() * screenSize.width;
    final randomY = math.Random().nextDouble() * screenSize.height;

    // Random ending positions
    final endX = math.Random().nextDouble() * screenSize.width;
    final endY = math.Random().nextDouble() * screenSize.height;

    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        final progress = _positionAnimation.value;
        final currentX = randomX + (endX - randomX) * progress;
        final currentY = randomY + (endY - randomY) * progress;

        return Positioned(
          left: currentX,
          top: currentY,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                width: 10.0 + (widget.index % 10),
                height: 10.0 + (widget.index % 10),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.rectangle,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Simple pulse animation for highlighting elements
class PulseAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double scaleRange;
  final Curve curve;

  const PulseAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.scaleRange = 0.1,
    this.curve = Curves.easeInOut,
  });

  @override
  State<PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<PulseAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.0 + widget.scaleRange,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    // Repeat the animation indefinitely
    _controller.repeat(reverse: true);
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
          child: widget.child,
        );
      },
    );
  }
}
