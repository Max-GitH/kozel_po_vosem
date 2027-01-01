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

  final leadIsTrump = leadSuit == trumpSuit;

  if (leadIsTrump) {
    // Заход козырем (в т.ч. валетом): нужно играть козырь, если он есть.
    final hasTrump = hand.any((c) => c.isTrump(trumpSuit));
    if (!hasTrump) {
      return true; // нет козыря — сброс любой
    }
    return card.isTrump(trumpSuit);
  }

  // Заход некозырной мастью: нужно следовать в масть (валет — не карта своей масти).
  final hasLeadSuit = hand.any((c) => c.suit == leadSuit && !c.isJack);
  if (hasLeadSuit) {
    return card.suit == leadSuit && !card.isJack;
  }

  // Нет масти — нужно играть козырь, если он есть; иначе сброс.
  final hasTrump = hand.any((c) => c.isTrump(trumpSuit));
  if (hasTrump) {
    return card.isTrump(trumpSuit);
  }
  return true;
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
