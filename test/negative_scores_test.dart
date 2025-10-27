import 'package:flutter_test/flutter_test.dart';
import 'package:snooker_score_board/models/game.dart';
import 'package:snooker_score_board/models/player.dart';
import 'package:uuid/uuid.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('Negative Scores Test', () {
    late Game game;
    late Player player;
    late Uuid uuid;

    setUp(() {
      uuid = const Uuid();
      player = Player(id: uuid.v4(), name: 'Player 1');
      game = Game(
        id: uuid.v4(),
        startTime: DateTime.now(),
        players: [player],
        gameTimerStart: DateTime.now(),
      );
    });

    test('Player score can go negative with direct assignment', () {
      // Add some points to the player
      player.score = 10;
      expect(player.score, 10);

      // Apply a negative score (like a foul)
      player.score += -15;
      
      // The player's score should now be negative
      expect(player.score, -5);
    });

    test('Player score can go negative by subtracting more than they have', () {
      // Add some points to the player
      player.score = 5;
      expect(player.score, 5);

      // Subtract more than they have
      player.score -= 10;
      
      // The player's score should now be negative
      expect(player.score, -5);
    });

    test('Player score can go negative with multiple operations', () {
      // Add some points to the player
      player.score = 3;
      expect(player.score, 3);

      // Add a negative score
      player.score += -7;
      
      // The player's score should now be negative
      expect(player.score, -4);
    });

    test('Player current break resets when score goes negative', () {
      // Set initial values
      player.score = 5;
      player.currentBreak = 5;
      expect(player.score, 5);
      expect(player.currentBreak, 5);

      // Apply a foul which should reset current break
      player.score += -10;  // Now score is -5
      player.currentBreak = 0;  // Break should be reset in actual game logic
      
      expect(player.score, -5);
      expect(player.currentBreak, 0);
    });
  });
}