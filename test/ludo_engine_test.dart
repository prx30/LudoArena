import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_arena/game/ludo_engine.dart';

void main() {
  group('LudoEngine rules', () {
    test('tokens leave base only on a six', () {
      final game = LudoEngine();
      expect(game.legalTokens(5), isEmpty);
      expect(game.legalTokens(6), [0, 1, 2, 3]);
    });

    test('a six moves a token out and grants another turn', () {
      final game = LudoEngine();
      final result = game.move(0, 6);
      expect(game.tokens[0][0], 0);
      expect(result.extraTurn, isTrue);
      expect(game.currentPlayer, 0);
    });

    test('overshooting home is not a legal move', () {
      final game = LudoEngine(tokens: [
        [55, -1, -1, -1], [-1, -1, -1, -1],
        [-1, -1, -1, -1], [-1, -1, -1, -1],
      ]);
      expect(game.legalTokens(3), isEmpty);
      expect(() => game.move(0, 3), throwsStateError);
    });

    test('exact roll finishes a token and grants another turn', () {
      final game = LudoEngine(tokens: [
        [54, -1, -1, -1], [-1, -1, -1, -1],
        [-1, -1, -1, -1], [-1, -1, -1, -1],
      ]);
      final result = game.move(0, 3);
      expect(game.tokens[0][0], LudoEngine.finished);
      expect(result.reachedHome, isTrue);
      expect(result.extraTurn, isTrue);
    });

    test('a token on a safe square cannot be captured', () {
      final game = LudoEngine(tokens: [
        [8, -1, -1, -1], [-1, -1, -1, -1],
        [-1, -1, -1, -1], [-1, -1, -1, -1],
      ], currentPlayer: 1);
      game.tokens[1][0] = 46;
      final result = game.move(0, 1);
      expect(result.captured, isFalse);
      expect(game.tokens[0][0], 8);
    });

    test('landing on an unsafe opponent square captures it', () {
      final game = LudoEngine(tokens: [
        [5, -1, -1, -1], [45, -1, -1, -1],
        [-1, -1, -1, -1], [-1, -1, -1, -1],
      ], currentPlayer: 0);
      final result = game.move(0, 1);
      expect(result.captured, isTrue);
      expect(game.tokens[1][0], -1);
      expect(result.extraTurn, isTrue);
    });

    test('a player wins after all four tokens reach home', () {
      final game = LudoEngine(tokens: [
        [57, 57, 57, 54], [-1, -1, -1, -1],
        [-1, -1, -1, -1], [-1, -1, -1, -1],
      ]);
      final result = game.move(3, 3);
      expect(game.winner, 0);
      expect(result.winner, 0);
    });

    test('a player with no legal move can pass', () {
      final game = LudoEngine();
      game.passTurn(2);
      expect(game.currentPlayer, 1);
    });
  });
}
