/// Core rules for a four-player Ludo match.
///
/// Token progress: -1 = base, 0..51 = shared track, 52..56 = home lane,
/// 57 = finished. A token may leave base only on a six and must reach 57
/// with an exact roll.
class LudoEngine {
  LudoEngine({List<List<int>>? tokens, this.currentPlayer = 0})
      : tokens = tokens == null
            ? List.generate(4, (_) => List<int>.filled(4, -1))
            : tokens.map((row) => List<int>.from(row)).toList() {
    if (this.tokens.length != 4 ||
        this.tokens.any((row) => row.length != 4) ||
        currentPlayer < 0 ||
        currentPlayer > 3) {
      throw ArgumentError('A Ludo game requires four players with four tokens each.');
    }
  }

  final List<List<int>> tokens;
  int currentPlayer;
  int? winner;

  static const int finished = 57;
  static const Set<int> safeSquares = {0, 8, 13, 21, 26, 34, 39, 47};

  /// Absolute shared-track index at which each player enters the board.
  static const List<int> startOffsets = [0, 13, 26, 39];

  bool get isFinished => winner != null;

  List<int> legalTokens(int dice) {
    if (dice < 1 || dice > 6 || isFinished) return [];
    final result = <int>[];
    for (var token = 0; token < 4; token++) {
      final progress = tokens[currentPlayer][token];
      if (progress == finished) continue;
      if (progress == -1) {
        if (dice == 6) result.add(token);
      } else if (progress + dice <= finished) {
        result.add(token);
      }
    }
    return result;
  }

  /// Applies a move and returns a summary of the turn.
  /// [extraTurn] is true for a six, a capture, or reaching home.
  LudoMoveResult move(int token, int dice) {
    final legal = legalTokens(dice);
    if (!legal.contains(token)) {
      throw StateError('That token cannot move with this dice roll.');
    }

    final oldProgress = tokens[currentPlayer][token];
    final newProgress = oldProgress == -1 ? 0 : oldProgress + dice;
    tokens[currentPlayer][token] = newProgress;

    var captured = false;
    if (newProgress <= 51) {
      final landing = (newProgress + startOffsets[currentPlayer]) % 52;
      if (!safeSquares.contains(landing)) {
        for (var player = 0; player < 4; player++) {
          if (player == currentPlayer) continue;
          for (var otherToken = 0; otherToken < 4; otherToken++) {
            final opponentProgress = tokens[player][otherToken];
            if (opponentProgress < 0 || opponentProgress > 51) continue;
            final opponentSquare =
                (opponentProgress + startOffsets[player]) % 52;
            if (opponentSquare == landing) {
              tokens[player][otherToken] = -1;
              captured = true;
            }
          }
        }
      }
    }

    final reachedHome = newProgress == finished;
    if (tokens[currentPlayer].every((p) => p == finished)) {
      winner = currentPlayer;
    }

    final extraTurn = dice == 6 || captured || reachedHome;
    final playerWhoMoved = currentPlayer;
    if (!extraTurn && winner == null) {
      currentPlayer = (currentPlayer + 1) % 4;
    }

    return LudoMoveResult(
      player: playerWhoMoved,
      token: token,
      from: oldProgress,
      to: newProgress,
      captured: captured,
      reachedHome: reachedHome,
      extraTurn: extraTurn,
      winner: winner,
    );
  }

  /// Passes the turn when no legal token exists for the rolled value.
  void passTurn(int dice) {
    if (legalTokens(dice).isNotEmpty) {
      throw StateError('A legal move exists; the player cannot pass.');
    }
    if (!isFinished) currentPlayer = (currentPlayer + 1) % 4;
  }
}

class LudoMoveResult {
  const LudoMoveResult({
    required this.player,
    required this.token,
    required this.from,
    required this.to,
    required this.captured,
    required this.reachedHome,
    required this.extraTurn,
    required this.winner,
  });

  final int player;
  final int token;
  final int from;
  final int to;
  final bool captured;
  final bool reachedHome;
  final bool extraTurn;
  final int? winner;
}
