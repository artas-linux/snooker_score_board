import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:snooker_score_board/providers/game_provider.dart';
import 'package:snooker_score_board/ui/widgets/color_ball_selector.dart';

class SnookerScoreControls extends StatelessWidget {
  final String playerId;
  final String playerName;

  const SnookerScoreControls({
    super.key,
    required this.playerId,
    required this.playerName,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scoring for $playerName',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),

                // Main action buttons: Foul, Foul with Value, and Add Score
                Row(
                  children: [
                    // Standard Foul Button
                    Expanded(
                      child: Semantics(
                        button: true,
                        label:
                            'Apply a standard 4-point foul to the opponent of $playerName',
                        child: ElevatedButton(
                          onPressed: () {
                            // Directly apply a 4-point foul
                            gameProvider.addFoulScore(playerId, points: 4);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade800,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.black.withOpacity(0.4),
                            elevation: 4,
                          ),
                          child: const Text('Foul'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Foul with specific value
                    Expanded(
                      child: Semantics(
                        button: true,
                        label:
                            'Apply foul with specific ball value to $playerName',
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _showFoulBallSelector(context, gameProvider),
                          icon: const Icon(Icons.remove,
                              size: 16, color: Colors.white70),
                          label: const Text('Foul-'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange.shade700,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.black.withOpacity(0.3),
                            elevation: 3,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Add Score Button
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: 'Add score for $playerName, opens ball selector',
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _showColorBallSelector(context, gameProvider),
                          icon:
                              const Icon(Icons.add, size: 20, color: Colors.white),
                          label: const Text('Add Score'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.black.withOpacity(0.4),
                            elevation: 4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showColorBallSelector(BuildContext context, GameProvider gameProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          insetPadding: const EdgeInsets.all(30),
          content: ColorBallSelector(
            onBallSelected: (points) {
              gameProvider.addStandardBall(playerId, points: points);
            },
          ),
        );
      },
    );
  }

  void _showFoulBallSelector(BuildContext context, GameProvider gameProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          insetPadding: const EdgeInsets.all(30),
          content: ColorBallSelector(
            useNegativeScores: true,
            enforceMinimumFoulValue: true, // Enforce minimum foul value of 4
            onBallSelected: (points) {
              // Apply the negative score (foul) to the player
              gameProvider.applyFoulWithSpecificValue(playerId, points: points);
            },
          ),
        );
      },
    );
  }
}
