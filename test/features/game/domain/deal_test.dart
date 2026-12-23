import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/services/dealer.dart';

void main() {
  test('deal gives 4 hands of 8 cards in 3-2-3 order clockwise', () {
    final deck = Deck.standard();
    final result = deal(deck, 1);

    expect(result.hands.length, 4);
    expect(result.hands.every((h) => h.length == 8), isTrue);
    expect(result.trumpChooserIndex, 1);
    expect(result.remaining, isEmpty);

    final allCards = result.hands.expand((h) => h).toList();
    expect(allCards.length, 32);
    expect(allCards.toSet().length, 32);

    expect(result.hands[1].sublist(0, 3), deck.sublist(0, 3));
    expect(result.hands[2].sublist(0, 3), deck.sublist(3, 6));
    expect(result.hands[0].sublist(0, 3), deck.sublist(9, 12));
  });

  test('deal rejects invalid deck size and duplicates', () {
    final deck = Deck.standard();
    expect(() => deal(deck.sublist(0, 31), 0), throwsArgumentError);

    final duplicateDeck = List.of(deck);
    duplicateDeck[1] = duplicateDeck[0];
    expect(() => deal(duplicateDeck, 0), throwsArgumentError);
  });
}
