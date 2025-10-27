import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A widget that creates a flip card animation effect when its child changes.
/// Based on the Flutter codelabs example but enhanced with additional features.
class FlipCardEffect extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final Axis flipAxis;
  final bool animateOnRebuild;

  const FlipCardEffect({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    this.flipAxis = Axis.horizontal,
    this.animateOnRebuild = true,
  });

  @override
  State<FlipCardEffect> createState() => _FlipCardEffectState();
}

class _FlipCardEffectState extends State<FlipCardEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _animation;
  Widget? _previousChild;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: widget.curve,
    );

    // Add listener to reset animation when completed
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animationController.reset();
        _previousChild = null;
      }
    });
  }

  @override
  void didUpdateWidget(covariant FlipCardEffect oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger animation when child changes
    if (widget.child.key != oldWidget.child.key && widget.animateOnRebuild) {
      _handleChildChanged(oldWidget.child);
    }
  }

  void _handleChildChanged(Widget previousChild) {
    _previousChild = previousChild;
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final rotationFraction = _animation.value;

        // Determine rotation matrix based on axis
        Matrix4 transform = Matrix4.identity();
        switch (widget.flipAxis) {
          case Axis.horizontal:
            transform.rotateY(rotationFraction * math.pi);
            break;
          case Axis.vertical:
            transform.rotateX(rotationFraction * math.pi);
            break;
        }

        return Transform(
          alignment: Alignment.center,
          transform: transform,
          child: _animationController.isAnimating
              ? rotationFraction < 0.5
                    ? _previousChild
                    : Transform(
                        transform: Matrix4.rotationZ(math.pi),
                        alignment: Alignment.center,
                        child: widget.child,
                      )
              : widget.child,
        );
      },
      child: widget.child,
    );
  }
}

/// A widget that creates a staggered flip effect for a list of widgets.
/// Each widget flips with a slight delay creating a wave-like effect.
class StaggeredFlipEffect extends StatefulWidget {
  final List<Widget> children;
  final Duration duration;
  final Curve curve;
  final Axis flipAxis;
  final double staggerDelayFactor;

  const StaggeredFlipEffect({
    super.key,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    this.flipAxis = Axis.horizontal,
    this.staggerDelayFactor = 0.1,
  });

  @override
  State<StaggeredFlipEffect> createState() => _StaggeredFlipEffectState();
}

class _StaggeredFlipEffectState extends State<StaggeredFlipEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: widget.curve,
    );

    // Start animation immediately
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.children.length, (index) {
        final staggeredDuration = Duration(
          milliseconds:
              (widget.duration.inMilliseconds *
                      (1.0 + widget.staggerDelayFactor * index))
                  .toInt(),
        );

        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final rotationFraction = _animation.value;

            // Apply staggered delay based on index
            final delayedFraction =
                (rotationFraction * (1.0 + widget.staggerDelayFactor * index))
                    .clamp(0.0, 1.0);

            Matrix4 transform = Matrix4.identity();
            switch (widget.flipAxis) {
              case Axis.horizontal:
                transform.rotateY(delayedFraction * math.pi);
                break;
              case Axis.vertical:
                transform.rotateX(delayedFraction * math.pi);
                break;
            }

            return Transform(
              alignment: Alignment.center,
              transform: transform,
              child: delayedFraction < 0.5
                  ? Opacity(
                      opacity: 1.0 - delayedFraction,
                      child: widget.children[index],
                    )
                  : Transform(
                      transform: Matrix4.rotationZ(math.pi),
                      alignment: Alignment.center,
                      child: Opacity(
                        opacity: delayedFraction,
                        child: widget.children[index],
                      ),
                    ),
            );
          },
        );
      }),
    );
  }
}
