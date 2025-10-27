import 'package:flutter/material.dart';

/// An enhanced flying score animation with advanced visual effects.
/// Features:
/// - Elastic movement with physics-based animation
/// - Scaling and fading effects
/// - Rotation during flight
/// - Particle effects on impact
/// - Color transitions based on score value
class EnhancedFlyingScoreAnimation extends StatefulWidget {
  final int scoreValue;
  final Offset startPosition;
  final Offset endPosition;
  final Color? color;
  final VoidCallback? onAnimationComplete;
  final Duration duration;

  const EnhancedFlyingScoreAnimation({
    super.key,
    required this.scoreValue,
    required this.startPosition,
    required this.endPosition,
    this.color,
    this.onAnimationComplete,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<EnhancedFlyingScoreAnimation> createState() =>
      _EnhancedFlyingScoreAnimationState();
}

class _EnhancedFlyingScoreAnimationState
    extends State<EnhancedFlyingScoreAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _positionAnimation;
  late final Animation<double> _rotationAnimation;

  // Particle animation controller
  late final AnimationController _particleController;
  late final Animation<double> _particleOpacityAnimation;
  late final Animation<double> _particleScaleAnimation;

  // Determine color based on score value
  Color getScoreColor() {
    if (widget.color != null) return widget.color!;

    if (widget.scoreValue >= 100) {
      return Colors.deepPurpleAccent;
    } else if (widget.scoreValue >= 50) {
      return Colors.orangeAccent;
    } else if (widget.scoreValue >= 20) {
      return Colors.blueAccent;
    } else {
      return Colors.greenAccent;
    }
  }

  @override
  void initState() {
    super.initState();

    // Main animation controller
    _controller = AnimationController(duration: widget.duration, vsync: this);

    // Particle effect controller
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Position animation with elastic curve for a bouncy effect
    _positionAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: widget.endPosition - widget.startPosition,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Scale animation - starts big, shrinks to normal size
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.5,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.8,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_controller);

    // Opacity animation - fades out slightly at the end
    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.7,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
    ]).animate(_controller);

    // Rotation animation for a spinning effect
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * 3.14159, // Full rotation
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Particle effects animations
    _particleOpacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _particleController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    _particleScaleAnimation = Tween<double>(begin: 0.5, end: 2.0).animate(
      CurvedAnimation(parent: _particleController, curve: Curves.easeOut),
    );

    // Start animations
    _controller.forward();

    // Add status listener for completion
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Start particle effects when main animation completes
        _particleController.forward();

        // Notify completion after a short delay to allow particles to finish
        Future.delayed(const Duration(milliseconds: 800), () {
          if (widget.onAnimationComplete != null) {
            widget.onAnimationComplete!();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scoreColor = getScoreColor();

    return Stack(
      children: [
        // Main flying score widget
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Positioned(
              left: widget.startPosition.dx,
              top: widget.startPosition.dy,
              child: Transform.translate(
                offset: _positionAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Opacity(
                      opacity: _opacityAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scoreColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: scoreColor.withValues(alpha: 0.6),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Text(
                          '+${widget.scoreValue}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        // Particle effects
        AnimatedBuilder(
          animation: _particleController,
          builder: (context, child) {
            return Positioned(
              left: widget.endPosition.dx,
              top: widget.endPosition.dy,
              child: IgnorePointer(
                child: Opacity(
                  opacity: _particleOpacityAnimation.value,
                  child: Transform.scale(
                    scale: _particleScaleAnimation.value,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scoreColor.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// A widget that creates a ripple effect animation, typically used when scoring points
class RippleScoreEffect extends StatefulWidget {
  final Offset position;
  final Color color;
  final double maxSize;
  final VoidCallback? onAnimationComplete;

  const RippleScoreEffect({
    super.key,
    required this.position,
    this.color = Colors.blue,
    this.maxSize = 100.0,
    this.onAnimationComplete,
  });

  @override
  State<RippleScoreEffect> createState() => _RippleScoreEffectState();
}

class _RippleScoreEffectState extends State<RippleScoreEffect>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _sizeAnimation = Tween<double>(
      begin: 0.0,
      end: widget.maxSize,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad));

    _opacityAnimation = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          widget.onAnimationComplete != null) {
        widget.onAnimationComplete!();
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
        return Positioned(
          left: widget.position.dx - _sizeAnimation.value / 2,
          top: widget.position.dy - _sizeAnimation.value / 2,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Container(
              width: _sizeAnimation.value,
              height: _sizeAnimation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.3),
                border: Border.all(
                  color: widget.color.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
