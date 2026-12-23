import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/apply_penalty.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/calculate_round_score.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/complete_deal.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/deal_first_three.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/play_card.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/resolve_trick.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/rotate_dealer.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/start_game.dart';

void main() {
  test('StartGame initializes state and validates dealerIndex', () {
    final state = const StartGame()(dealerIndex: 2);
    expect(state.dealerIndex, 2);
    expect(state.roundState.dealerIndex, 2);
    expect(state.roundState.roundNumber, 1);
    expect(state.penaltyTotals, [0, 0]);
    expect(state.roundState.trumpChooserIndex, 3);

    expect(() => const StartGame()(dealerIndex: 4), throwsRangeError);
    expect(() => const StartGame()(dealerIndex: -1), throwsRangeError);
  });

  test('DealFirstThree fills hands with 3 cards and leaves 20 in deck', () {
    final start = const StartGame()(dealerIndex: 0);
    final after = const DealFirstThree()(start, Deck.standard());
    expect(after.roundState.hands.every((h) => h.length == 3), isTrue);
    expect(after.roundState.remainingDeck.length, 20);
  });

  test('CompleteDeal Declared and Refused set trump metadata and chooser praiseByTeam', () {
    final start = const StartGame()(dealerIndex: 1);
    final firstThree = const DealFirstThree()(start, Deck.standard());

    final declared = const CompleteDeal()(
      firstThree,
      const Declared(Suit.hearts),
    );
    expect(declared.roundState.trumpSuit, Suit.hearts);
    expect(declared.roundState.trumpSource, TrumpSource.declared);
    expect(declared.roundState.flippedCard, isNull);
    expect(declared.roundState.praiseByTeam, 0);
    expect(declared.roundState.currentPlayerIndex, 2);

    final refused = const CompleteDeal()(firstThree, const Refused());
    final last = firstThree.roundState.remainingDeck.last;
    expect(refused.roundState.flippedCard, last);
    expect(refused.roundState.trumpSuit, last.suit);
    expect(refused.roundState.trumpSource, TrumpSource.dealerLastCard);
    expect(refused.roundState.praiseByTeam, 0);
  });

  test('PlayCard validates trump presence and follow-suit rules', () {
    final start = const StartGame()(dealerIndex: 0);
    final firstThree = const DealFirstThree()(start, Deck.standard());

    expect(
      () => const PlayCard()(
        firstThree,
        1,
        firstThree.roundState.hands[1].first,
      ),
      throwsStateError,
    );

    final dealt = const CompleteDeal()(firstThree, const Declared(Suit.spades));
    final leader = dealt.roundState.currentPlayerIndex!;
    final firstCard = dealt.roundState.hands[leader].first;
    final afterFirst = const PlayCard()(dealt, leader, firstCard);
    final leadSuit = afterFirst.roundState.leadSuit!;
    expect(leadSuit, firstCard.suit);

    for (var p = 0; p < 4; p++) {
      if (p == leader) {
        continue;
      }
      final h = afterFirst.roundState.hands[p];
      final leadCards = h.where((c) => c.suit == leadSuit).toList();
      final offCards = h.where((c) => c.suit != leadSuit).toList();
      if (leadCards.isNotEmpty && offCards.isNotEmpty) {
        expect(
          () => const PlayCard()(afterFirst, p, offCards.first),
          throwsArgumentError,
        );
        break;
      }
    }

    final nextPlayer = afterFirst.roundState.currentPlayerIndex!;
    final hand = afterFirst.roundState.hands[nextPlayer];
    final validCard = hand.firstWhere(
      (c) => c.suit == leadSuit,
      orElse: () => hand.first,
    );
    final afterValid = const PlayCard()(afterFirst, nextPlayer, validCard);
    expect(afterValid.roundState.hands[nextPlayer].contains(validCard), isFalse);
    expect(afterValid.roundState.currentTrickPlays.length, 2);
  });

  test('ResolveTrick awards points, counts tricks and resets trick state', () {
    final start = const StartGame()(dealerIndex: 0);
    final firstThree = const DealFirstThree()(start, Deck.standard());
    final dealt = const CompleteDeal()(firstThree, const Declared(Suit.clubs));

    var state = dealt;
    final leader = state.roundState.currentPlayerIndex!;
    for (var i = 0; i < 4; i++) {
      final p = state.roundState.currentPlayerIndex!;
      final hand = state.roundState.hands[p];
      final lead = state.roundState.leadSuit;
      final card = hand.firstWhere(
        (c) =>
            lead == null ||
            c.suit == lead ||
            hand.every((h) => h.suit != lead),
      );
      state = const PlayCard()(state, p, card);
    }
    expect(state.roundState.currentTrickPlays.length, 4);

    final after = const ResolveTrick()(state, leader);
    final totalPoints =
        after.roundState.teamPoints[0] + after.roundState.teamPoints[1];
    expect(totalPoints, greaterThan(0));
    expect(after.roundState.trickCounts[0] + after.roundState.trickCounts[1], 1);
    expect(after.roundState.currentTrickPlays, isEmpty);
    expect(after.roundState.leadSuit, isNull);

    expect(
      () => const ResolveTrick()(after, 0),
      throwsStateError,
    );
  });

  test('CalculateRoundScore delegates to calculateRoundResult', () {
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        teamPoints: [61, 59],
      ),
    );
    final result = const CalculateRoundScore()(state);
    expect(result.teamAWon, isTrue);

    const bad = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        teamPoints: [60, 61],
      ),
    );
    expect(() => const CalculateRoundScore()(bad), throwsArgumentError);
  });

  test('ApplyPenalty handles 60:60 and regular loss via state', () {
    const sixty = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 1,
        teamPoints: [60, 60],
        trickCounts: [4, 4],
      ),
      dealerIndex: 1,
    );
    final afterSixty = const ApplyPenalty()(sixty);
    expect(afterSixty.penaltyTotals, [0, 1]);

    const regularLoss = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        teamPoints: [61, 59],
        trickCounts: [5, 3],
        praiseByTeam: 1,
      ),
      dealerIndex: 0,
    );
    final afterLoss = const ApplyPenalty()(regularLoss);
    expect(afterLoss.penaltyTotals, [0, 2]);
  });

  test('RotateDealer advances index and round number, keeps penalties', () {
    const state = GameState(
      roundState: RoundState(roundNumber: 3, dealerIndex: 2),
      penaltyTotals: [4, 1],
      dealerIndex: 2,
    );
    final next = const RotateDealer()(state);
    expect(next.dealerIndex, 3);
    expect(next.roundState.dealerIndex, 3);
    expect(next.roundState.roundNumber, 4);
    expect(next.penaltyTotals, [4, 1]);
  });
}
