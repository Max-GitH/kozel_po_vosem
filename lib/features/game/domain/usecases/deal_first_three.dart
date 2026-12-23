import '../entities/card.dart';
import '../entities/game_state.dart';
import '../services/dealer.dart' as dealer_service;

class DealFirstThree {
  const DealFirstThree();

  GameState call(GameState state, List<Card> deck) {
    final dealerIndex = state.roundState.dealerIndex;
    final firstThree = dealer_service.dealFirstThree(deck, dealerIndex);
    return state.copyWith(
      roundState: state.roundState.copyWith(
        hands: firstThree.hands,
        remainingDeck: firstThree.remainingDeck,
      ),
    );
  }
}
