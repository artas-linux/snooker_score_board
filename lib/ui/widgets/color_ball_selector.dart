import 'package:flutter/material.dart';
import 'package:snooker_score_board/ui/widgets/animated_ball_selector.dart';

class ColorBallSelector extends StatelessWidget {
  final Function(int points) onBallSelected;
  final bool useNegativeScores; // Whether to show negative scores (for fouls)
  final bool
  enforceMinimumFoulValue; // Whether to enforce minimum foul value of 4

  const ColorBallSelector({
    super.key,
    required this.onBallSelected,
    this.useNegativeScores = false,
    this.enforceMinimumFoulValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBallSelector(
      onBallSelected: onBallSelected,
      useNegativeScores: useNegativeScores,
      enforceMinimumFoulValue: enforceMinimumFoulValue,
    );
  }
}
