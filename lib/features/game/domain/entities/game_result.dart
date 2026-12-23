import 'game_state.dart';

enum GameEndReason { penaltyLimit, other }

class GameResult {
  const GameResult({
    required this.winnerTeam,
    required this.loserTeam,
    required this.finalPenalties,
    required this.roundsPlayed,
    required this.reason,
  });

  final int winnerTeam;
  final int loserTeam;
  final List<int> finalPenalties;
  final int roundsPlayed;
  final GameEndReason reason;
}

GameResult buildGameResult(
  GameState state, {
  GameEndReason reason = GameEndReason.penaltyLimit,
}) {
  final penalties = state.penaltyTotals;
  if (penalties.length != 2) {
    throw StateError('penaltyTotals must contain 2 entries');
  }
  final a = penalties[0];
  final b = penalties[1];
  if (a < 12 && b < 12) {
    throw StateError('Game is not over: penaltyTotals=$penalties');
  }

  int loserTeam;
  if (a >= 12 && b >= 12) {
    if (a > b) {
      loserTeam = 0;
    } else if (b > a) {
      loserTeam = 1;
    } else {
      loserTeam = state.dealerIndex % 2;
    }
  } else if (a >= 12) {
    loserTeam = 0;
  } else {
    loserTeam = 1;
  }

  return GameResult(
    winnerTeam: 1 - loserTeam,
    loserTeam: loserTeam,
    finalPenalties: List<int>.unmodifiable(penalties),
    roundsPlayed: state.roundState.roundNumber,
    reason: reason,
  );
}
