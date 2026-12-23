import '../entities/game_state.dart';
import '../entities/round_result.dart';

class CalculateRoundScore {
  const CalculateRoundScore();

  RoundResult call(GameState state) {
    final points = state.roundState.teamPoints;
    if (points.length != 2) {
      throw StateError('teamPoints must contain 2 entries');
    }
    return calculateRoundResult(points[0], points[1]);
  }
}
