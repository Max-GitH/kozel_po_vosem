import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_result.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/domain/services/trick_rules.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/apply_penalty.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/play_game.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/play_round.dart';

List<Card> buildDeckForHands(List<List<Card>> hands, int dealerIndex) {
  final deck = <Card>[];
  final start = (dealerIndex + 1) % 4;
  final indices = List<int>.filled(4, 0);

  void dealRounds(int rounds) {
    for (var r = 0; r < rounds; r++) {
      for (var offset = 0; offset < 4; offset++) {
        final p = (start + offset) % 4;
        deck.add(hands[p][indices[p]++]);
      }
    }
  }

  dealRounds(3);
  dealRounds(2);
  dealRounds(3);
  return deck;
}

List<Card> suitHand(Suit suit) => [
      for (final rank in Rank.values) Card(suit: suit, rank: rank),
    ];

Card pickHighestValid(List<Card> hand, Suit? lead, Suit trump) {
  final valid = hand.where((c) => isValidPlay(hand, c, lead, trump)).toList();
  const order = <Rank>[
    Rank.jack,
    Rank.ace,
    Rank.ten,
    Rank.king,
    Rank.queen,
    Rank.nine,
    Rank.eight,
    Rank.seven,
  ];
  for (final rank in order) {
    for (final c in valid) {
      if (c.rank == rank) return c;
    }
  }
  return valid.first;
}

Card pickFirstValid(List<Card> hand, Suit? lead, Suit trump) {
  return hand.firstWhere(
    (c) => isValidPlay(hand, c, lead, trump),
    orElse: () => hand.first,
  );
}

List<List<Card>> highTeam0Hands() => [
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.jack),
        const Card(suit: Suit.spades, rank: Rank.jack),
        const Card(suit: Suit.hearts, rank: Rank.jack),
        const Card(suit: Suit.diamonds, rank: Rank.jack),
        const Card(suit: Suit.clubs, rank: Rank.ace),
        const Card(suit: Suit.spades, rank: Rank.ace),
        const Card(suit: Suit.hearts, rank: Rank.ace),
        const Card(suit: Suit.diamonds, rank: Rank.ace),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.queen),
        const Card(suit: Suit.spades, rank: Rank.queen),
        const Card(suit: Suit.hearts, rank: Rank.queen),
        const Card(suit: Suit.diamonds, rank: Rank.queen),
        const Card(suit: Suit.clubs, rank: Rank.nine),
        const Card(suit: Suit.spades, rank: Rank.nine),
        const Card(suit: Suit.hearts, rank: Rank.nine),
        const Card(suit: Suit.diamonds, rank: Rank.nine),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.ten),
        const Card(suit: Suit.spades, rank: Rank.ten),
        const Card(suit: Suit.hearts, rank: Rank.ten),
        const Card(suit: Suit.diamonds, rank: Rank.ten),
        const Card(suit: Suit.clubs, rank: Rank.king),
        const Card(suit: Suit.spades, rank: Rank.king),
        const Card(suit: Suit.hearts, rank: Rank.king),
        const Card(suit: Suit.diamonds, rank: Rank.king),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.eight),
        const Card(suit: Suit.spades, rank: Rank.eight),
        const Card(suit: Suit.hearts, rank: Rank.eight),
        const Card(suit: Suit.diamonds, rank: Rank.eight),
        const Card(suit: Suit.clubs, rank: Rank.seven),
        const Card(suit: Suit.spades, rank: Rank.seven),
        const Card(suit: Suit.hearts, rank: Rank.seven),
        const Card(suit: Suit.diamonds, rank: Rank.seven),
      ],
    ];

List<List<Card>> highTeam1Hands() => [
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.queen),
        const Card(suit: Suit.spades, rank: Rank.queen),
        const Card(suit: Suit.hearts, rank: Rank.queen),
        const Card(suit: Suit.diamonds, rank: Rank.queen),
        const Card(suit: Suit.clubs, rank: Rank.nine),
        const Card(suit: Suit.spades, rank: Rank.nine),
        const Card(suit: Suit.hearts, rank: Rank.nine),
        const Card(suit: Suit.diamonds, rank: Rank.nine),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.jack),
        const Card(suit: Suit.spades, rank: Rank.jack),
        const Card(suit: Suit.hearts, rank: Rank.jack),
        const Card(suit: Suit.diamonds, rank: Rank.jack),
        const Card(suit: Suit.clubs, rank: Rank.ace),
        const Card(suit: Suit.spades, rank: Rank.ace),
        const Card(suit: Suit.hearts, rank: Rank.ace),
        const Card(suit: Suit.diamonds, rank: Rank.ace),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.eight),
        const Card(suit: Suit.spades, rank: Rank.eight),
        const Card(suit: Suit.hearts, rank: Rank.eight),
        const Card(suit: Suit.diamonds, rank: Rank.eight),
        const Card(suit: Suit.clubs, rank: Rank.seven),
        const Card(suit: Suit.spades, rank: Rank.seven),
        const Card(suit: Suit.hearts, rank: Rank.seven),
        const Card(suit: Suit.diamonds, rank: Rank.seven),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.ten),
        const Card(suit: Suit.spades, rank: Rank.ten),
        const Card(suit: Suit.hearts, rank: Rank.ten),
        const Card(suit: Suit.diamonds, rank: Rank.ten),
        const Card(suit: Suit.clubs, rank: Rank.king),
        const Card(suit: Suit.spades, rank: Rank.king),
        const Card(suit: Suit.hearts, rank: Rank.king),
        const Card(suit: Suit.diamonds, rank: Rank.king),
      ],
    ];

void main() {
  test('decidePenalty throws StateError when praiseByTeam is null (not 60:60)', () {
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        teamPoints: [61, 59],
        trickCounts: [5, 3],
        praiseByTeam: null,
      ),
      dealerIndex: 0,
    );
    expect(() => decidePenalty(state), throwsStateError);
    expect(() => const ApplyPenalty()(state), throwsStateError);
  });

  test('PlayRound: normal round penalizes loser, rotates dealer, game not over', () {
    const initial = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      dealerIndex: 0,
    );
    final outcome = const PlayRound()(
      initial,
      RoundInput(
        deck: Deck.standard(),
        trumpChoice: const Declared(Suit.spades),
      ),
    );

    expect(outcome.roundResult.teamAPoints + outcome.roundResult.teamBPoints, 120);
    expect(outcome.penalty, inInclusiveRange(1, 6));
    expect(outcome.state.penaltyTotals.reduce((a, b) => a + b), outcome.penalty);
    expect(outcome.isGameOver, isFalse);
    expect(outcome.gameResult, isNull);
    expect(outcome.state.dealerIndex, 1);
    expect(outcome.state.roundState.roundNumber, 2);
  });

  test('PlayRound: reaching 12 ends game, dealer is NOT rotated', () {
    final hands = highTeam0Hands();
    final deck = buildDeckForHands(hands, 0);
    expect(deck.length, 32);
    expect(deck.toSet().length, 32);

    const initial = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      penaltyTotals: [0, 6],
      dealerIndex: 0,
    );

    final outcome = const PlayRound()(
      initial,
      RoundInput(
        deck: deck,
        trumpChoice: const Declared(Suit.spades),
        cardSelector: (p, hand, lead, trump) {
          if (p % 2 == 0) {
            return pickHighestValid(hand, lead, trump);
          }
          return pickFirstValid(hand, lead, trump);
        },
      ),
    );

    expect(outcome.isGameOver, isTrue);
    expect(outcome.gameResult, isNotNull);
    expect(outcome.gameResult!.loserTeam, 1);
    expect(outcome.gameResult!.winnerTeam, 0);
    expect(outcome.gameResult!.finalPenalties[1], greaterThanOrEqualTo(12));
    expect(outcome.gameResult!.roundsPlayed, 1);
    expect(outcome.state.dealerIndex, 0);
  });


  test('PlayRound: 60:60 gives +1 to dealer team (jack always trump)', () {
    // Козырь ♣ (объявлен), раздающий 0 (команда A), лидер — P1.
    // Валидный по новым правилам сценарий из 8 взяток даёт 60:60.
    final hands = <List<Card>>[
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.ace),
        const Card(suit: Suit.clubs, rank: Rank.jack),
        const Card(suit: Suit.spades, rank: Rank.ace),
        const Card(suit: Suit.spades, rank: Rank.seven),
        const Card(suit: Suit.hearts, rank: Rank.queen),
        const Card(suit: Suit.hearts, rank: Rank.jack),
        const Card(suit: Suit.diamonds, rank: Rank.ten),
        const Card(suit: Suit.diamonds, rank: Rank.nine),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.ten),
        const Card(suit: Suit.clubs, rank: Rank.eight),
        const Card(suit: Suit.spades, rank: Rank.ten),
        const Card(suit: Suit.spades, rank: Rank.eight),
        const Card(suit: Suit.hearts, rank: Rank.ace),
        const Card(suit: Suit.hearts, rank: Rank.nine),
        const Card(suit: Suit.diamonds, rank: Rank.ace),
        const Card(suit: Suit.diamonds, rank: Rank.jack),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.king),
        const Card(suit: Suit.clubs, rank: Rank.seven),
        const Card(suit: Suit.spades, rank: Rank.king),
        const Card(suit: Suit.spades, rank: Rank.nine),
        const Card(suit: Suit.hearts, rank: Rank.king),
        const Card(suit: Suit.hearts, rank: Rank.eight),
        const Card(suit: Suit.diamonds, rank: Rank.king),
        const Card(suit: Suit.diamonds, rank: Rank.eight),
      ],
      <Card>[
        const Card(suit: Suit.clubs, rank: Rank.queen),
        const Card(suit: Suit.clubs, rank: Rank.nine),
        const Card(suit: Suit.spades, rank: Rank.queen),
        const Card(suit: Suit.spades, rank: Rank.jack),
        const Card(suit: Suit.hearts, rank: Rank.ten),
        const Card(suit: Suit.hearts, rank: Rank.seven),
        const Card(suit: Suit.diamonds, rank: Rank.queen),
        const Card(suit: Suit.diamonds, rank: Rank.seven),
      ],
    ];
    final deck = buildDeckForHands(hands, 0);
    expect(deck.length, 32);
    expect(deck.toSet().length, 32);

    var playedCount = 0;
    final plannedTricks = <List<Card>>[
      const [
        Card(suit: Suit.clubs, rank: Rank.ten),
        Card(suit: Suit.clubs, rank: Rank.king),
        Card(suit: Suit.clubs, rank: Rank.queen),
        Card(suit: Suit.clubs, rank: Rank.ace),
      ],
      const [
        Card(suit: Suit.clubs, rank: Rank.jack),
        Card(suit: Suit.clubs, rank: Rank.eight),
        Card(suit: Suit.clubs, rank: Rank.seven),
        Card(suit: Suit.clubs, rank: Rank.nine),
      ],
      const [
        Card(suit: Suit.spades, rank: Rank.ace),
        Card(suit: Suit.spades, rank: Rank.ten),
        Card(suit: Suit.spades, rank: Rank.king),
        Card(suit: Suit.spades, rank: Rank.queen),
      ],
      const [
        Card(suit: Suit.spades, rank: Rank.seven),
        Card(suit: Suit.spades, rank: Rank.eight),
        Card(suit: Suit.spades, rank: Rank.nine),
        Card(suit: Suit.spades, rank: Rank.jack),
      ],
      const [
        Card(suit: Suit.hearts, rank: Rank.ten),
        Card(suit: Suit.hearts, rank: Rank.queen),
        Card(suit: Suit.hearts, rank: Rank.ace),
        Card(suit: Suit.hearts, rank: Rank.king),
      ],
      const [
        Card(suit: Suit.hearts, rank: Rank.nine),
        Card(suit: Suit.hearts, rank: Rank.eight),
        Card(suit: Suit.hearts, rank: Rank.seven),
        Card(suit: Suit.hearts, rank: Rank.jack),
      ],
      const [
        Card(suit: Suit.diamonds, rank: Rank.ten),
        Card(suit: Suit.diamonds, rank: Rank.ace),
        Card(suit: Suit.diamonds, rank: Rank.king),
        Card(suit: Suit.diamonds, rank: Rank.queen),
      ],
      const [
        Card(suit: Suit.diamonds, rank: Rank.jack),
        Card(suit: Suit.diamonds, rank: Rank.eight),
        Card(suit: Suit.diamonds, rank: Rank.seven),
        Card(suit: Suit.diamonds, rank: Rank.nine),
      ],
    ];

    const initial = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      dealerIndex: 0,
    );

    final outcome = const PlayRound()(
      initial,
      RoundInput(
        deck: deck,
        trumpChoice: const Declared(Suit.clubs),
        cardSelector: (p, hand, lead, trump) {
          final trick = playedCount ~/ 4;
          final offset = playedCount % 4;
          playedCount++;
          if (trick < 8) {
            final card = plannedTricks[trick][offset];
            return hand.firstWhere((c) => c == card);
          }
          return pickFirstValid(hand, lead, trump);
        },
      ),
    );

    expect(outcome.roundResult.teamAPoints, 60);
    expect(outcome.roundResult.teamBPoints, 60);
    expect(outcome.roundResult.isSixtySixty, isTrue);
    expect(outcome.penalty, 1);
    expect(outcome.penalizedTeam, 0);
    expect(outcome.state.penaltyTotals, [1, 0]);
  });

  test('PlayGame: full game to 12, team A wins after 2 rounds', () {
    final hands = highTeam0Hands();
    const initial = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      dealerIndex: 0,
    );

    final result = const PlayGame(maxRounds: 10)(
      initial,
      (roundIndex) {
        final dealer = roundIndex % 4;
        final deck = buildDeckForHands(hands, dealer);
        return RoundInput(
          deck: deck,
          trumpChoice: const Declared(Suit.spades),
          cardSelector: (p, hand, lead, trump) {
            if (p % 2 == 0) {
              return pickHighestValid(hand, lead, trump);
            }
            return pickFirstValid(hand, lead, trump);
          },
        );
      },
    );

    expect(result.winnerTeam, 0);
    expect(result.loserTeam, 1);
    expect(result.finalPenalties[1], greaterThanOrEqualTo(12));
    expect(result.finalPenalties[0], 0);
    expect(result.roundsPlayed, greaterThanOrEqualTo(2));
    expect(result.reason, GameEndReason.penaltyLimit);
  });

  test('PlayGame: full game to 12, team B wins after 2 rounds', () {
    final hands = highTeam1Hands();
    const initial = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      dealerIndex: 0,
    );

    final result = const PlayGame(maxRounds: 10)(
      initial,
      (roundIndex) {
        final dealer = roundIndex % 4;
        final deck = buildDeckForHands(hands, dealer);
        return RoundInput(
          deck: deck,
          trumpChoice: const Declared(Suit.spades),
          cardSelector: (p, hand, lead, trump) {
            if (p % 2 == 1) {
              return pickHighestValid(hand, lead, trump);
            }
            return pickFirstValid(hand, lead, trump);
          },
        );
      },
    );

    expect(result.winnerTeam, 1);
    expect(result.loserTeam, 0);
    expect(result.finalPenalties[0], greaterThanOrEqualTo(12));
    expect(result.finalPenalties[1], 0);
    expect(result.roundsPlayed, greaterThanOrEqualTo(2));
    expect(result.reason, GameEndReason.penaltyLimit);
  });

  test('PlayGame: infinite loop protection throws StateError after maxRounds', () {
    const initial = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      dealerIndex: 0,
    );
    expect(
      () => const PlayGame(maxRounds: 1)(
        initial,
        (i) => RoundInput(
          deck: Deck.standard(),
          trumpChoice: const Declared(Suit.spades),
        ),
      ),
      throwsStateError,
    );
  });

  test('buildGameResult handles simultaneous >=12', () {
    const higherB = GameState(
      roundState: RoundState(roundNumber: 3, dealerIndex: 0),
      penaltyTotals: [12, 13],
      dealerIndex: 0,
    );
    final r1 = buildGameResult(higherB);
    expect(r1.loserTeam, 1);
    expect(r1.winnerTeam, 0);

    const equal = GameState(
      roundState: RoundState(roundNumber: 3, dealerIndex: 1),
      penaltyTotals: [12, 12],
      dealerIndex: 1,
    );
    final r2 = buildGameResult(equal);
    expect(r2.loserTeam, 1);
    expect(r2.winnerTeam, 0);

    const notOver = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      penaltyTotals: [11, 11],
    );
    expect(() => buildGameResult(notOver), throwsStateError);
  });
}
