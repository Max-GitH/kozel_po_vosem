import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';

void main() {
  test('Card entity can be created', () {
    const card = Card(suit: Suit.hearts, rank: Rank.ace);
    expect(card.suit, Suit.hearts);
    expect(card.rank, Rank.ace);
    expect(card.toString(), 'Card(ace of hearts)');
  });

  test('Cards with same suit and rank are equal', () {
    const a = Card(suit: Suit.spades, rank: Rank.ten);
    const b = Card(suit: Suit.spades, rank: Rank.ten);
    const c = Card(suit: Suit.spades, rank: Rank.nine);
    expect(a, equals(b));
    expect(a, isNot(equals(c)));
  });
}
