import 'package:flutter/material.dart';

/// An animated ball selector with flip effects for snooker scoring
class AnimatedBallSelector extends StatefulWidget {
  final Function(int points) onBallSelected;
  final bool useNegativeScores;
  final bool enforceMinimumFoulValue;

  const AnimatedBallSelector({
    super.key,
    required this.onBallSelected,
    this.useNegativeScores = false,
    this.enforceMinimumFoulValue = false,
  });

  @override
  State<AnimatedBallSelector> createState() => _AnimatedBallSelectorState();
}

class _AnimatedBallSelectorState extends State<AnimatedBallSelector>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    // Start entrance animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snookerBalls = [
      {'emoji': '🔴', 'points': 1},
      {'emoji': '🟡', 'points': 2},
      {'emoji': '🟢', 'points': 3},
      {'emoji': '🟤', 'points': 4},
      {'emoji': '🔵', 'points': 5},
      {'emoji': '🌸', 'points': 6}, // Pink
      {'emoji': '⚫', 'points': 7}, // Black
    ];

    // Create balls with negative points if using negative scores
    final displayedBalls = widget.useNegativeScores
        ? snookerBalls.map((ball) {
            int originalPoints = ball['points'] as int;
            // If enforcing minimum foul value and original points are less than 4, use 4
            int adjustedPoints =
                widget.enforceMinimumFoulValue && originalPoints < 4
                ? 4
                : originalPoints;
            return {'emoji': ball['emoji'], 'points': -adjustedPoints};
          }).toList()
        : snookerBalls;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 350,
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.grey.shade900, Colors.black87],
          ),
          borderRadius: const BorderRadius.all(Radius.circular(25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.7),
              spreadRadius: 3,
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              child: Text(
                widget.enforceMinimumFoulValue
                    ? 'SELECT FOUL VALUE (MIN 4)'
                    : (widget.useNegativeScores
                          ? 'SELECT FOUL VALUE'
                          : 'SELECT BALL VALUE'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Wrap(
              spacing: 20.0,
              runSpacing: 20.0,
              alignment: WrapAlignment.center,
              children: List.generate(displayedBalls.length, (index) {
                final ball = displayedBalls[index];
                int points = ball['points'] as int;
                String label = _generateBallLabel(points.abs());

                return _AnimatedBallWidget(
                  ball: ball,
                  label: label,
                  onTap: () {
                    int selectedPoints = points;
                    // If enforcing minimum foul value and using negative scores
                    // and the absolute value of points is less than 4, use -4
                    if (widget.enforceMinimumFoulValue &&
                        widget.useNegativeScores &&
                        points.abs() < 4) {
                      selectedPoints = -4;
                    }
                    Navigator.of(context).pop(); // Close the modal
                    widget.onBallSelected(selectedPoints);
                  },
                );
              }),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 5,
              ),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateBallLabel(int points) {
    switch (points) {
      case 1:
        return 'Red Ball (1 pt)';
      case 2:
        return 'Yellow Ball (2 pts)';
      case 3:
        return 'Green Ball (3 pts)';
      case 4:
        return 'Brown Ball (4 pts)';
      case 5:
        return 'Blue Ball (5 pts)';
      case 6:
        return 'Pink Ball (6 pts)';
      case 7:
        return 'Black Ball (7 pts)';
      default:
        return '$points Points';
    }
  }
}

/// Individual animated ball widget with flip effect
class _AnimatedBallWidget extends StatefulWidget {
  final Map<String, dynamic> ball;
  final String label;
  final VoidCallback onTap;

  const _AnimatedBallWidget({
    required this.ball,
    required this.label,
    required this.onTap,
  });

  @override
  State<_AnimatedBallWidget> createState() => _AnimatedBallWidgetState();
}

class _AnimatedBallWidgetState extends State<_AnimatedBallWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _rotationAnimation = Tween<double>(
      begin: -0.1,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    // Start animation with slight delay for staggered effect
    Future.delayed(const Duration(milliseconds: 100), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int points = widget.ball['points'] as int;
    Color ballColor = _getBallColor(points);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: GestureDetector(
              onTap: () {
                // Add a little bounce effect on tap
                _controller.reverse().then((_) {
                  _controller.forward();
                });
                widget.onTap();
              },
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ballColor,
                  boxShadow: [
                    BoxShadow(
                      color: ballColor.withValues(alpha: 0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Center the emoji
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        widget.ball['emoji'] as String,
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                    // Display the point value in the bottom right corner
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          points.abs().toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getBallColor(int points) {
    switch (points.abs()) {
      case 1:
        return Colors.red.shade700;
      case 2:
        return Colors.yellow.shade700;
      case 3:
        return Colors.green.shade700;
      case 4:
        return Colors.brown.shade700;
      case 5:
        return Colors.blue.shade700;
      case 6:
        return Colors.pink.shade300;
      case 7:
        return Colors.grey.shade900;
      default:
        return Colors.purple.shade700;
    }
  }
}
