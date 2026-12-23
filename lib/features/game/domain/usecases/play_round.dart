import '../entities/card.dart';
import '../entities/game_result.dart';
import '../entities/game_state.dart';
import '../entities/round_result.dart';
import '../entities/suit.dart';
import '../entities/trump_choice.dart';
import '../services/trick_rules.dart';
import 'apply_penalty.dart';
import 'calculate_round_score.dart';
import 'complete_deal.dart';
import 'deal_first_three.dart';
import 'play_card.dart';
import 'resolve_trick.dart';
import 'rotate_dealer.dart';

typedef CardSelector = Card Function(
  int playerIndex,
  List<Card> hand,
  Suit? leadSuit,
  Suit trumpSuit,
);

class RoundInput {
  const RoundInput({
    required this.deck,
    required this.trumpChoice,
    this.cardSelector,
  });

  final List<Card> deck;
  final TrumpChoice trumpChoice;
  final CardSelector? cardSelector;
}

class RoundOutcome {
  const RoundOutcome({
    required this.state,
    required this.roundResult,
    required this.penalty,
    required this.penalizedTeam,
    required this.isGameOver,
    this.gameResult,
  });

  final GameState state;
  final RoundResult roundResult;
  final int penalty;
  final int penalizedTeam;
  final bool isGameOver;
  final GameResult? gameResult;
}

class PlayRound {
  const PlayRound();

  RoundOutcome call(GameState state, RoundInput input) {
    if (state.isGameOver) {
      throw StateError('Cannot play a round when game is already over');
    }

    var current = const DealFirstThree()(state, input.deck);
    current = const CompleteDeal()(current, input.trumpChoice);

    var leader =
        current.roundState.currentPlayerIndex ?? (current.dealerIndex + 1) % 4;

    for (var trick = 0; trick < 8; trick++) {
      for (var move = 0; move < 4; move++) {
        final p = current.roundState.currentPlayerIndex!;
        final hand = current.roundState.hands[p];
        final lead = current.roundState.leadSuit;
        final trump = current.roundState.trumpSuit!;
        final selector = input.cardSelector ?? _defaultSelector;
        final card = selector(p, hand, lead, trump);
        current = const PlayCard()(current, p, card);
      }
      current = const ResolveTrick()(current, leader);
      leader = current.roundState.currentPlayerIndex ?? leader;
    }

    final roundResult = const CalculateRoundScore()(current);
    final decision = decidePenalty(current);
    final afterPenalty =
        current.applyPenalty(decision.teamIndex, decision.penalty);

    if (afterPenalty.isGameOver) {
      final result = buildGameResult(afterPenalty);
      return RoundOutcome(
        state: afterPenalty,
        roundResult: roundResult,
        penalty: decision.penalty,
        penalizedTeam: decision.teamIndex,
        isGameOver: true,
        gameResult: result,
      );
    }

    final next = const RotateDealer()(afterPenalty);
    return RoundOutcome(
      state: next,
      roundResult: roundResult,
      penalty: decision.penalty,
      penalizedTeam: decision.teamIndex,
      isGameOver: false,
    );
  }

  static Card _defaultSelector(
    int playerIndex,
    List<Card> hand,
    Suit? leadSuit,
    Suit trumpSuit,
  ) {
    return hand.firstWhere(
      (c) => isValidPlay(hand, c, leadSuit, trumpSuit),
      orElse: () => hand.first,
    );
  }
}
