import 'player.dart';
import 'round_state.dart';

class GameState {
  const GameState({
    required this.players,
    required this.roundState,
    this.penaltyTotals = const [0, 0],
    this.dealerIndex = 0,
  });

  final List<Player> players;
  final RoundState roundState;
  final List<int> penaltyTotals;
  final int dealerIndex;

  int get dealerTeam => dealerIndex % 2;

  bool get isGameOver => penaltyTotals.any((points) => points >= 12);

  GameState applyPenalty(int teamIndex, int penalty) {
    if (teamIndex < 0 || teamIndex > 1) {
      throw RangeError.range(teamIndex, 0, 1, 'teamIndex');
    }
    if (penalty < 0) {
      throw ArgumentError.value(penalty, 'penalty', 'must be non-negative');
    }

    final nextTotals = List<int>.from(penaltyTotals);
    nextTotals[teamIndex] += penalty;

    return GameState(
      players: players,
      roundState: roundState,
      penaltyTotals: nextTotals,
      dealerIndex: dealerIndex,
    );
  }
}
