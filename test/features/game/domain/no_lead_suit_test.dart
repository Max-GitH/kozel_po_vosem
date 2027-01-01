import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/services/trick_rules.dart';

void main() {
  test('no lead suit, has trump: any card valid', () {
    const hand = <Card>[
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.ace),
    ];
    expect(isValidPlay(hand, hand[0], Suit.diamonds, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[1], Suit.diamonds, Suit.spades), isTrue);
  });

  test('no lead suit, no trump: any card valid', () {
    const hand = <Card>[
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.clubs, rank: Rank.seven),
    ];
    expect(isValidPlay(hand, hand[0], Suit.diamonds, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[1], Suit.diamonds, Suit.spades), isTrue);
  });

  test('has lead suit: only lead suit cards valid', () {
    const hand = <Card>[
      Card(suit: Suit.diamonds, rank: Rank.seven),
      Card(suit: Suit.diamonds, rank: Rank.ace),
      Card(suit: Suit.hearts, rank: Rank.ace),
    ];
    expect(isValidPlay(hand, hand[0], Suit.diamonds, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[1], Suit.diamonds, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[2], Suit.diamonds, Suit.spades), isFalse);
  });

  test('lead trump, has trump: only trumps valid', () {
    const hand = <Card>[
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.jack),
      Card(suit: Suit.clubs, rank: Rank.ace),
    ];
    expect(isValidPlay(hand, hand[0], Suit.spades, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[1], Suit.spades, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[2], Suit.spades, Suit.spades), isFalse);
  });

  test('lead trump, no trump: any card valid', () {
    const hand = <Card>[
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.clubs, rank: Rank.seven),
    ];
    expect(isValidPlay(hand, hand[0], Suit.spades, Suit.spades), isTrue);
    expect(isValidPlay(hand, hand[1], Suit.spades, Suit.spades), isTrue);
  });
}
