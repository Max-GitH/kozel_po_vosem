import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';

void main() {
  test('standard deck has 32 unique cards with 8 ranks and 4 suits', () {
    final deck = Deck.standard();
    expect(deck.length, 32);
    expect(deck.toSet().length, 32);
    expect(Rank.values.length, 8);
    expect(Suit.values.length, 4);

    for (final suit in Suit.values) {
      expect(deck.where((c) => c.suit == suit).length, 8);
    }

    expect(deck.map((c) => c.rank).toSet(), Rank.values.toSet());
  });

  test('card points follow rules and deck total is 120', () {
    expect(const Card(suit: Suit.clubs, rank: Rank.ace).points, 11);
    expect(const Card(suit: Suit.clubs, rank: Rank.ten).points, 10);
    expect(const Card(suit: Suit.clubs, rank: Rank.king).points, 4);
    expect(const Card(suit: Suit.clubs, rank: Rank.queen).points, 3);
    expect(const Card(suit: Suit.clubs, rank: Rank.jack).points, 2);
    expect(const Card(suit: Suit.clubs, rank: Rank.nine).points, 0);
    expect(const Card(suit: Suit.clubs, rank: Rank.eight).points, 0);
    expect(const Card(suit: Suit.clubs, rank: Rank.seven).points, 0);

    final total = Deck.standard().fold<int>(0, (sum, card) => sum + card.points);
    expect(total, 120);
  });
}
