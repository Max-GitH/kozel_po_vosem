import '../entities/game_state.dart';
import '../entities/round_state.dart';

class StartGame {
  const StartGame();

  GameState call({int dealerIndex = 0}) {
    if (dealerIndex < 0 || dealerIndex > 3) {
      throw RangeError.range(dealerIndex, 0, 3, 'dealerIndex');
    }
    return GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: dealerIndex),
      penaltyTotals: const <int>[0, 0],
      dealerIndex: dealerIndex,
    );
  }
}
