import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/services/trick_rules.dart';

void main() {
  test('jack trump order: clubs > spades > hearts > diamonds', () {
    const clubsJack = Card(suit: Suit.clubs, rank: Rank.jack);
    const spadesJack = Card(suit: Suit.spades, rank: Rank.jack);
    const heartsJack = Card(suit: Suit.hearts, rank: Rank.jack);
    const diamondsJack = Card(suit: Suit.diamonds, rank: Rank.jack);

    expect(clubsJack.beats(spadesJack, Suit.hearts, Suit.hearts), isTrue);
    expect(spadesJack.beats(heartsJack, Suit.hearts, Suit.hearts), isTrue);
    expect(heartsJack.beats(diamondsJack, Suit.hearts, Suit.hearts), isTrue);
    expect(diamondsJack.beats(clubsJack, Suit.hearts, Suit.hearts), isFalse);
  });

  test('suit rank order: ace > ten > king > queen > nine > eight > seven', () {
    const ordered = <Rank>[
      Rank.ace,
      Rank.ten,
      Rank.king,
      Rank.queen,
      Rank.nine,
      Rank.eight,
      Rank.seven,
    ];

    for (var i = 0; i < ordered.length - 1; i++) {
      final higher = Card(suit: Suit.spades, rank: ordered[i]);
      final lower = Card(suit: Suit.spades, rank: ordered[i + 1]);
      expect(higher.beats(lower, Suit.hearts, Suit.spades), isTrue);
      expect(lower.beats(higher, Suit.hearts, Suit.spades), isFalse);
    }
  });

  test('trump beats non-trump', () {
    const plays = <Card>[
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.clubs, rank: Rank.seven),
    ];
    expect(resolveTrick(plays, Suit.hearts, Suit.clubs), 1);
  });

  test('jack beats non-jack trump and two jacks compare by jack order', () {
    const jackPlays = <Card>[
      Card(suit: Suit.clubs, rank: Rank.ace),
      Card(suit: Suit.spades, rank: Rank.jack),
    ];
    expect(resolveTrick(jackPlays, Suit.hearts, Suit.clubs), 1);

    const twoJacks = <Card>[
      Card(suit: Suit.spades, rank: Rank.jack),
      Card(suit: Suit.clubs, rank: Rank.jack),
    ];
    expect(resolveTrick(twoJacks, Suit.hearts, Suit.hearts), 1);
  });

  test('non-jack trumps compare by suit rank and lead suit wins without trumps', () {
    const trumps = <Card>[
      Card(suit: Suit.clubs, rank: Rank.seven),
      Card(suit: Suit.clubs, rank: Rank.ace),
    ];
    expect(resolveTrick(trumps, Suit.hearts, Suit.clubs), 1);

    const noTrumps = <Card>[
      Card(suit: Suit.hearts, rank: Rank.ten),
      Card(suit: Suit.hearts, rank: Rank.ace),
    ];
    expect(resolveTrick(noTrumps, Suit.hearts, Suit.spades), 1);
  });

  test('off-suit non-trump cannot beat lead suit', () {
    const plays = <Card>[
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.diamonds, rank: Rank.ace),
    ];
    expect(resolveTrick(plays, Suit.hearts, Suit.clubs), 0);
  });

  test('isValidPlay enforces follow suit and allows any when void', () {
    const hand = <Card>[
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.ace),
    ];
    const spadeAce = Card(suit: Suit.spades, rank: Rank.ace);
    const heartSeven = Card(suit: Suit.hearts, rank: Rank.seven);

    expect(isValidPlay(hand, spadeAce, Suit.hearts, Suit.clubs), isFalse);
    expect(isValidPlay(hand, heartSeven, Suit.hearts, Suit.clubs), isTrue);
    expect(isValidPlay(hand, spadeAce, null, Suit.clubs), isTrue);

    const voidHand = <Card>[Card(suit: Suit.spades, rank: Rank.ace)];
    expect(isValidPlay(voidHand, spadeAce, Suit.hearts, Suit.clubs), isTrue);
  });

  test('jack is never a card of its nominal suit (follow-suit)', () {
    // Заход ♥ (не козырь), козырь ♣. В руке J♥ (валет — козырь) и A♠.
    // В ♥ нет не-валета → J♥ не считается ♥, нужно играть козырь/сброс.
    const hand = <Card>[
      Card(suit: Suit.hearts, rank: Rank.jack),
      Card(suit: Suit.spades, rank: Rank.ace),
    ];
    const spadeAce = Card(suit: Suit.spades, rank: Rank.ace);
    const heartJack = Card(suit: Suit.hearts, rank: Rank.jack);

    // У игрока есть козырь J♥ → обязан играть его; A♠ (не козырь) — невалиден.
    expect(isValidPlay(hand, spadeAce, Suit.hearts, Suit.clubs), isFalse);
    // J♥ — козырь (валет) → валиден.
    expect(isValidPlay(hand, heartJack, Suit.hearts, Suit.clubs), isTrue);
  });

  test('lead by jack forces trump (follow-suit: trump suit)', () {
    // Заход J♦ → leadSuit = trumpSuit (♠). У игрока есть козырь J♥.
    const hand = <Card>[
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.jack),
      Card(suit: Suit.diamonds, rank: Rank.ace),
    ];
    const heartSeven = Card(suit: Suit.hearts, rank: Rank.seven);
    const heartJack = Card(suit: Suit.hearts, rank: Rank.jack);
    const diamondAce = Card(suit: Suit.diamonds, rank: Rank.ace);

    // leadSuit = ♠ (козырь). Должен играть козырь: J♥ — да, остальные — нет.
    expect(isValidPlay(hand, heartJack, Suit.spades, Suit.spades), isTrue);
    expect(isValidPlay(hand, heartSeven, Suit.spades, Suit.spades), isFalse);
    expect(isValidPlay(hand, diamondAce, Suit.spades, Suit.spades), isFalse);
  });

  test('lead by non-trump suit: jacks of that suit are not following suit', () {
    // Заход ♦ (не козырь), козырь ♠. Рука: J♦ (козырь), 7♦ (не валет).
    const hand = <Card>[
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.diamonds, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.ace),
    ];
    const jackDiamonds = Card(suit: Suit.diamonds, rank: Rank.jack);
    const sevenDiamonds = Card(suit: Suit.diamonds, rank: Rank.seven);
    const aceHearts = Card(suit: Suit.hearts, rank: Rank.ace);

    // Есть ♦ (7♦) → обязан играть ♦ не-валетом.
    expect(isValidPlay(hand, sevenDiamonds, Suit.diamonds, Suit.spades), isTrue);
    expect(isValidPlay(hand, jackDiamonds, Suit.diamonds, Suit.spades), isFalse);
    expect(isValidPlay(hand, aceHearts, Suit.diamonds, Suit.spades), isFalse);

    // Если ♦ (не валетов) нет — обязан играть козырь (J♦ — козырь).
    const handNoDiamonds = <Card>[
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.hearts, rank: Rank.ace),
    ];
    expect(
      isValidPlay(handNoDiamonds, jackDiamonds, Suit.diamonds, Suit.spades),
      isTrue,
    );
    expect(
      isValidPlay(handNoDiamonds, aceHearts, Suit.diamonds, Suit.spades),
      isFalse,
    );
  });

  test('jacks beat trump ace; J♦ beats A(trump) and K(trump)', () {
    const plays = <Card>[
      Card(suit: Suit.spades, rank: Rank.ace), // trump ♠ ace
      Card(suit: Suit.diamonds, rank: Rank.jack), // jack (always trump)
    ];
    expect(resolveTrick(plays, Suit.spades, Suit.spades), 1);

    const plays2 = <Card>[
      Card(suit: Suit.spades, rank: Rank.king),
      Card(suit: Suit.diamonds, rank: Rank.jack),
    ];
    expect(resolveTrick(plays2, Suit.spades, Suit.spades), 1);
  });
}
