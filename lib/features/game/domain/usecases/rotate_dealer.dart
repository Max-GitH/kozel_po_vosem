import '../entities/game_state.dart';
import '../entities/round_state.dart';
import '../services/dealer.dart' as dealer_service;

class RotateDealer {
  const RotateDealer();

  GameState call(GameState state) {
    final nextDealer = dealer_service.rotateDealer(state.dealerIndex);
    return GameState(
      roundState: RoundState(
        roundNumber: state.roundState.roundNumber + 1,
        dealerIndex: nextDealer,
      ),
      penaltyTotals: state.penaltyTotals,
      dealerIndex: nextDealer,
    );
  }
}
