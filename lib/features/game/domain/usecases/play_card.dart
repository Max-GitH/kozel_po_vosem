import '../entities/card.dart';
import '../entities/game_state.dart';
import '../services/trick_rules.dart';

class PlayCard {
  const PlayCard();

  GameState call(GameState state, int playerIndex, Card card) {
    if (playerIndex < 0 || playerIndex > 3) {
      throw RangeError.range(playerIndex, 0, 3, 'playerIndex');
    }
    final round = state.roundState;
    final trumpSuit = round.trumpSuit;
    if (trumpSuit == null) {
      throw StateError('Trump suit is not set');
    }
    final hand = round.hands[playerIndex];
    if (!isValidPlay(hand, card, round.leadSuit, trumpSuit)) {
      throw ArgumentError('Invalid card play');
    }

    final newHands = <List<Card>>[
      for (var i = 0; i < 4; i++)
        if (i == playerIndex)
          List<Card>.from(hand)..remove(card)
        else
          List<Card>.from(round.hands[i]),
    ];
    final newTrickPlays = <Card>[...round.currentTrickPlays, card];
    final newLeadSuit = round.leadSuit ??
        (card.isTrump(trumpSuit) ? trumpSuit : card.suit);

    return state.copyWith(
      roundState: round.copyWith(
        hands: newHands,
        currentTrickPlays: newTrickPlays,
        leadSuit: newLeadSuit,
        currentPlayerIndex: (playerIndex + 1) % 4,
      ),
    );
  }
}
