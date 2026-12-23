import 'dart:math';

import 'card.dart';
import 'rank.dart';
import 'suit.dart';

class Deck {
  const Deck._();

  static List<Card> standard() {
    final cards = <Card>[];
    for (final suit in Suit.values) {
      for (final rank in Rank.values) {
        cards.add(Card(suit: suit, rank: rank));
      }
    }
    return cards;
  }

  static List<Card> shuffled({Random? random}) {
    final cards = standard();
    cards.shuffle(random);
    return cards;
  }
}
