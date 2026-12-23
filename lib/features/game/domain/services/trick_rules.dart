import '../entities/card.dart';
import '../entities/suit.dart';

bool isValidPlay(
  List<Card> hand,
  Card card,
  Suit? leadSuit,
  Suit trumpSuit,
) {
  if (!hand.contains(card)) {
    return false;
  }
  if (leadSuit == null) {
    return true;
  }

  final hasLeadSuit = hand.any((c) => c.suit == leadSuit);
  if (!hasLeadSuit) {
    return true;
  }

  return card.suit == leadSuit;
}

int resolveTrick(List<Card> plays, Suit leadSuit, Suit trumpSuit) {
  if (plays.isEmpty) {
    throw ArgumentError('plays must not be empty');
  }

  var winnerIndex = 0;
  for (var i = 1; i < plays.length; i++) {
    if (plays[i].beats(plays[winnerIndex], trumpSuit, leadSuit)) {
      winnerIndex = i;
    }
  }
  return winnerIndex;
}
