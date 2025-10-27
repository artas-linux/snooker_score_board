import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:animate_do/animate_do.dart';

/// Century celebration animation for when a player achieves a 100+ break
class CenturyCelebration extends StatefulWidget {
  final String playerName;
  final int breakValue;
  final VoidCallback? onCelebrationComplete;

  const CenturyCelebration({
    super.key,
    required this.playerName,
    required this.breakValue,
    this.onCelebrationComplete,
  });

  @override
  State<CenturyCelebration> createState() => _CenturyCelebrationState();
}

class _CenturyCelebrationState extends State<CenturyCelebration>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  late final Animation<double> _rotationAnimation;

  // Confetti controller
  late final AnimationController _confettiController;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Scale animation with elastic effect
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Opacity animation
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );

    // Rotation animation
    _rotationAnimation = Tween<double>(
      begin: -0.3,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Confetti controller
    _confettiController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Start the animation sequence
    _startAnimationSequence();
  }

  void _startAnimationSequence() {
    _controller.forward().then((_) {
      // Start confetti after the main animation
      _confettiController.forward();

      // Notify completion after delay to allow animations to finish
      Future.delayed(const Duration(seconds: 2), () {
        if (widget.onCelebrationComplete != null) {
          widget.onCelebrationComplete!();
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background overlay
          Container(color: Colors.black.withValues(alpha: 0.7)),

          // Confetti particles
          ..._buildConfettiParticles(),

          // Main celebration content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.deepPurpleAccent,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withValues(
                              alpha: 0.8,
                            ),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Add a spinning star animation using Flutter Spinkit
                          SpinKitRotatingCircle(
                            color: Colors.yellow,
                            size: 80.0,
                          ),
                          const SizedBox(height: 20),
                          // Add a pulsing text effect using Animate Do
                          FadeInUp(
                            child: Text(
                              'CENTURY!',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.yellow.shade300,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FadeInUp(
                            delay: const Duration(milliseconds: 200),
                            child: Text(
                              widget.playerName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FadeInUp(
                            delay: const Duration(milliseconds: 400),
                            child: Text(
                              'Break: ${widget.breakValue}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildConfettiParticles() {
    return List.generate(60, (index) {
      return AnimatedBuilder(
        animation: _confettiController,
        builder: (context, child) {
          final progress = _confettiController.value;
          final random = math.Random(index);

          // Calculate position and animation values
          final startAngle = random.nextDouble() * math.pi * 2;
          final distance = 200.0 * progress;
          final x =
              MediaQuery.of(context).size.width / 2 +
              math.cos(startAngle) *
                  distance *
                  (random.nextDouble() * 0.8 + 0.2);
          final y =
              MediaQuery.of(context).size.height / 2 -
              math.sin(startAngle) *
                  distance *
                  (random.nextDouble() * 0.8 + 0.2);

          // Color selection
          final colors = [
            Colors.red,
            Colors.blue,
            Colors.green,
            Colors.yellow,
            Colors.purple,
            Colors.orange,
          ];
          final color = colors[index % colors.length];

          // Calculate size and rotation
          final size = 8.0 + (index % 5);
          final rotation = startAngle + (progress * math.pi * 4);

          // Opacity based on progress
          final opacity = math.max(0.0, math.min(1.0, 1.5 - (progress * 1.5)));

          return Positioned(
            left: x,
            top: y,
            child: Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: rotation,
                child: Container(
                  width: size,
                  height: size * 2,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

/// A simplified century celebration that can be displayed inline in the UI
class InlineCenturyCelebration extends StatefulWidget {
  final String playerName;
  final int breakValue;
  final Duration duration;
  final VoidCallback? onCelebrationComplete;

  const InlineCenturyCelebration({
    super.key,
    required this.playerName,
    required this.breakValue,
    this.duration = const Duration(milliseconds: 1500),
    this.onCelebrationComplete,
  });

  @override
  State<InlineCenturyCelebration> createState() =>
      _InlineCenturyCelebrationState();
}

class _InlineCenturyCelebrationState extends State<InlineCenturyCelebration>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(duration: widget.duration, vsync: this);

    // Scale animation
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
    ]).animate(_controller);

    // Opacity animation
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Start animation and notify when complete
    _controller.forward().then((_) {
      if (widget.onCelebrationComplete != null) {
        widget.onCelebrationComplete!();
      }
    });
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
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.deepPurpleAccent,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withValues(alpha: 0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Add a spinning star using Flutter Spinkit
                  SpinKitPulse(color: Colors.yellow, size: 20.0),
                  const SizedBox(width: 8),
                  // Add a bounce effect to the text using Animate Do
                  BounceInLeft(
                    child: Text(
                      'Century Break!',
                      style: TextStyle(
                        color: Colors.yellow.shade100,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CenturyCelebrationState extends State<CenturyCelebration>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  late final Animation<double> _rotationAnimation;

  // Confetti controller
  late final AnimationController _confettiController;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Scale animation with elastic effect
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Opacity animation
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );

    // Rotation animation
    _rotationAnimation = Tween<double>(
      begin: -0.3,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Confetti controller
    _confettiController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Start the animation sequence
    _startAnimationSequence();
  }

  void _startAnimationSequence() {
    _controller.forward().then((_) {
      // Start confetti after the main animation
      _confettiController.forward();

      // Notify completion after delay to allow animations to finish
      Future.delayed(const Duration(seconds: 2), () {
        if (widget.onCelebrationComplete != null) {
          widget.onCelebrationComplete!();
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background overlay
          Container(color: Colors.black.withValues(alpha: 0.7)),

          // Confetti particles
          ..._buildConfettiParticles(),

          // Main celebration content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.deepPurpleAccent,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withValues(
                              alpha: 0.8,
                            ),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            size: 80,
                            color: Colors.yellow,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'CENTURY!',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.yellow.shade300,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.playerName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Break: ${widget.breakValue}',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildConfettiParticles() {
    return List.generate(60, (index) {
      return AnimatedBuilder(
        animation: _confettiController,
        builder: (context, child) {
          final progress = _confettiController.value;
          final random = math.Random(index);

          // Calculate position and animation values
          final startAngle = random.nextDouble() * math.pi * 2;
          final distance = 200.0 * progress;
          final x =
              MediaQuery.of(context).size.width / 2 +
              math.cos(startAngle) *
                  distance *
                  (random.nextDouble() * 0.8 + 0.2);
          final y =
              MediaQuery.of(context).size.height / 2 -
              math.sin(startAngle) *
                  distance *
                  (random.nextDouble() * 0.8 + 0.2);

          // Color selection
          final colors = [
            Colors.red,
            Colors.blue,
            Colors.green,
            Colors.yellow,
            Colors.purple,
            Colors.orange,
          ];
          final color = colors[index % colors.length];

          // Calculate size and rotation
          final size = 8.0 + (index % 5);
          final rotation = startAngle + (progress * math.pi * 4);

          // Opacity based on progress
          final opacity = math.max(0.0, math.min(1.0, 1.5 - (progress * 1.5)));

          return Positioned(
            left: x,
            top: y,
            child: Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: rotation,
                child: Container(
                  width: size,
                  height: size * 2,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

/// A simplified century celebration that can be displayed inline in the UI
class InlineCenturyCelebration extends StatefulWidget {
  final String playerName;
  final int breakValue;
  final Duration duration;
  final VoidCallback? onCelebrationComplete;

  const InlineCenturyCelebration({
    super.key,
    required this.playerName,
    required this.breakValue,
    this.duration = const Duration(milliseconds: 1500),
    this.onCelebrationComplete,
  });

  @override
  State<InlineCenturyCelebration> createState() =>
      _InlineCenturyCelebrationState();
}

class _InlineCenturyCelebrationState extends State<InlineCenturyCelebration>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(duration: widget.duration, vsync: this);

    // Scale animation
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
    ]).animate(_controller);

    // Opacity animation
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Start animation and notify when complete
    _controller.forward().then((_) {
      if (widget.onCelebrationComplete != null) {
        widget.onCelebrationComplete!();
      }
    });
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
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.deepPurpleAccent,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withValues(alpha: 0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.yellow, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Century Break!',
                    style: TextStyle(
                      color: Colors.yellow.shade100,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
