import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/first_three_result.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/domain/services/dealer.dart';

void main() {
  test('dealFirstThree deals 3 cards clockwise from dealer+1 and leaves 20', () {
    final deck = Deck.standard();
    final result = dealFirstThree(deck, 0);

    expect(result.dealerIndex, 0);
    expect(result.trumpChooserIndex, 1);
    expect(result.hands.length, 4);
    expect(result.hands.every((h) => h.length == 3), isTrue);
    expect(result.remainingDeck.length, 20);

    expect(result.hands[1][0], deck[0]);
    expect(result.hands[2][0], deck[1]);
    expect(result.hands[3][0], deck[2]);
    expect(result.hands[0][0], deck[3]);
    expect(result.hands[1][1], deck[4]);

    final all = <dynamic>[...result.hands.expand((h) => h), ...result.remainingDeck];
    expect(all.length, 32);
    expect(all.toSet().length, 32);
  });

  test('trumpChooserIndex is (dealer+1)%4 for all dealers', () {
    final deck = Deck.standard();
    for (var dealer = 0; dealer < 4; dealer++) {
      final r = dealFirstThree(deck, dealer);
      expect(r.trumpChooserIndex, (dealer + 1) % 4);
    }
  });

  test('completeDeal Declared sets trumpSuit, source and praiseByTeam', () {
    final deck = Deck.standard();
    final firstThree = dealFirstThree(deck, 1);
    final result = completeDeal(firstThree, const Declared(Suit.spades));

    expect(result.hands.length, 4);
    expect(result.hands.every((h) => h.length == 8), isTrue);
    expect(result.dealerIndex, 1);
    expect(result.trumpChooserIndex, 2);
    expect(result.trumpSuit, Suit.spades);
    expect(result.trumpSource, TrumpSource.declared);
    expect(result.flippedCard, isNull);
    expect(result.praiseByTeam, 0);
  });

  test('completeDeal Refused flips dealer last card, keeps it in hand, praiseByTeam = chooserTeam', () {
    final deck = Deck.standard();
    final firstThree = dealFirstThree(deck, 2);
    final lastCard = firstThree.remainingDeck.last;
    final result = completeDeal(firstThree, const Refused());

    expect(result.hands.every((h) => h.length == 8), isTrue);
    expect(result.trumpSource, TrumpSource.dealerLastCard);
    expect(result.flippedCard, lastCard);
    expect(result.trumpSuit, lastCard.suit);
    expect(result.praiseByTeam, 1);
    expect(result.hands[2].contains(lastCard), isTrue);
  });

  test('dealFirstThree rejects invalid deck size, duplicates and dealerIndex', () {
    final deck = Deck.standard();
    expect(() => dealFirstThree(deck.sublist(0, 31), 0), throwsArgumentError);
    final dup = List.of(deck);
    dup[1] = dup[0];
    expect(() => dealFirstThree(dup, 0), throwsArgumentError);
    expect(() => dealFirstThree(deck, 4), throwsRangeError);
    expect(() => dealFirstThree(deck, -1), throwsRangeError);
  });

  test('completeDeal validates firstThree and rotateDealer cycles', () {
    final bad = FirstThreeResult(
      hands: const [[], [], [], []],
      dealerIndex: 0,
      remainingDeck: const [],
    );
    expect(() => completeDeal(bad, const Refused()), throwsArgumentError);
    expect(rotateDealer(0), 1);
    expect(rotateDealer(3), 0);
    expect(() => rotateDealer(4), throwsRangeError);
  });
}
