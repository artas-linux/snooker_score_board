import 'package:flutter_test/flutter_test.dart';
import 'package:snooker_score_board/models/game.dart';
import 'package:snooker_score_board/models/player.dart';
import 'package:snooker_score_board/providers/game_provider.dart';
import 'package:uuid/uuid.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('GameProvider Negative Scores Test', () {
    late GameProvider gameProvider;

    setUp(() {
      // Create a GameProvider without initializing the storage service
      gameProvider = GameProvider(useStorage: false);
      // Start a new game with one player
      gameProvider.startNewGame(['Player 1']);
    });

    test('Player score can go negative with applyFoulWithSpecificValue', () {
      final playerId = gameProvider.currentGame!.players[0].id;
      
      // Add some points to the player
      gameProvider.currentGame!.players[0].score = 10;
      expect(gameProvider.currentGame!.players[0].score, 10);

      // Apply a foul with more points than the player has (should go negative)
      gameProvider.applyFoulWithSpecificValue(playerId, points: -15);
      
      // The player's score should now be negative
      expect(gameProvider.currentGame!.players[0].score, -5);
    });

    test('Player score can go negative with applyPenaltyToPlayer', () {
      final playerId = gameProvider.currentGame!.players[0].id;
      
      // Add some points to the player
      gameProvider.currentGame!.players[0].score = 5;
      expect(gameProvider.currentGame!.players[0].score, 5);

      // Apply a penalty with more points than the player has
      gameProvider.applyPenaltyToPlayer(playerId, points: 10);
      
      // The player's score should now be negative
      expect(gameProvider.currentGame!.players[0].score, -5);
    });

    test('Player score can go negative with addDirectScore using negative points', () {
      final playerId = gameProvider.currentGame!.players[0].id;
      
      // Add some points to the player
      gameProvider.currentGame!.players[0].score = 3;
      expect(gameProvider.currentGame!.players[0].score, 3);

      // Add a negative direct score
      gameProvider.addDirectScore(playerId, points: -7);
      
      // The player's score should now be negative
      expect(gameProvider.currentGame!.players[0].score, -4);
    });

    test('Current break resets when negative score is applied via foul', () {
      final playerId = gameProvider.currentGame!.players[0].id;
      
      // Set up player with some score and a current break
      gameProvider.currentGame!.players[0].score = 8;
      gameProvider.currentGame!.players[0].currentBreak = 8;
      expect(gameProvider.currentGame!.players[0].score, 8);
      expect(gameProvider.currentGame!.players[0].currentBreak, 8);

      // Apply a foul that makes the score go negative
      gameProvider.applyFoulWithSpecificValue(playerId, points: -12);
      
      // The player's score should now be negative and current break should be reset
      expect(gameProvider.currentGame!.players[0].score, -4);
      expect(gameProvider.currentGame!.players[0].currentBreak, 0);
    });

    test('Current break resets when negative score is applied via penalty', () {
      final playerId = gameProvider.currentGame!.players[0].id;
      
      // Set up player with some score and a current break
      gameProvider.currentGame!.players[0].score = 6;
      gameProvider.currentGame!.players[0].currentBreak = 6;
      expect(gameProvider.currentGame!.players[0].score, 6);
      expect(gameProvider.currentGame!.players[0].currentBreak, 6);

      // Apply a penalty that makes the score go negative
      gameProvider.applyPenaltyToPlayer(playerId, points: 9);
      
      // The player's score should now be negative and current break should be reset
      expect(gameProvider.currentGame!.players[0].score, -3);
      expect(gameProvider.currentGame!.players[0].currentBreak, 0);
    });
  });
}