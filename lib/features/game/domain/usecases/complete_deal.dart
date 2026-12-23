import '../entities/first_three_result.dart';
import '../entities/game_state.dart';
import '../entities/trump_choice.dart';
import '../services/dealer.dart' as dealer_service;

class CompleteDeal {
  const CompleteDeal();

  GameState call(GameState state, TrumpChoice trumpChoice) {
    final round = state.roundState;
    final firstThree = FirstThreeResult(
      hands: round.hands,
      dealerIndex: round.dealerIndex,
      remainingDeck: round.remainingDeck,
    );
    final dealResult = dealer_service.completeDeal(firstThree, trumpChoice);
    return state.copyWith(
      roundState: round.copyWith(
        hands: dealResult.hands,
        remainingDeck: const <Never>[],
        trumpSuit: dealResult.trumpSuit,
        trumpSource: dealResult.trumpSource,
        flippedCard: dealResult.flippedCard,
        praiseByTeam: dealResult.praiseByTeam,
        currentPlayerIndex: (dealResult.dealerIndex + 1) % 4,
      ),
    );
  }
}
