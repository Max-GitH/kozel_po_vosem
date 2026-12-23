import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/domain/services/trick_rules.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/apply_penalty.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/calculate_round_score.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/complete_deal.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/deal_first_three.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/play_card.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/resolve_trick.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/rotate_dealer.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/start_game.dart';

void main() {
  test('full round cycle: start -> deal3 -> declare -> complete -> 8 tricks -> score -> penalty -> rotate', () {
    var state = const StartGame()(dealerIndex: 0);
    state = const DealFirstThree()(state, Deck.standard());
    expect(state.roundState.hands.every((h) => h.length == 3), isTrue);

    state = const CompleteDeal()(state, const Declared(Suit.spades));
    expect(state.roundState.hands.every((h) => h.length == 8), isTrue);
    expect(state.roundState.trumpSuit, Suit.spades);

    var leader = (state.dealerIndex + 1) % 4;
    for (var trick = 0; trick < 8; trick++) {
      for (var move = 0; move < 4; move++) {
        final p = state.roundState.currentPlayerIndex!;
        final hand = state.roundState.hands[p];
        final lead = state.roundState.leadSuit;
        final trump = state.roundState.trumpSuit!;
        final card = hand.firstWhere(
          (c) => isValidPlay(hand, c, lead, trump),
        );
        state = const PlayCard()(state, p, card);
      }
      state = const ResolveTrick()(state, leader);
      leader = state.roundState.currentPlayerIndex!;
    }

    expect(state.roundState.hands.every((h) => h.isEmpty), isTrue);
    final total = state.roundState.teamPoints[0] + state.roundState.teamPoints[1];
    expect(total, 120);
    expect(
      state.roundState.trickCounts[0] + state.roundState.trickCounts[1],
      8,
    );

    final score = const CalculateRoundScore()(state);
    expect(score.teamAPoints + score.teamBPoints, 120);

    final afterPenalty = const ApplyPenalty()(state);
    final penaltySum =
        afterPenalty.penaltyTotals[0] + afterPenalty.penaltyTotals[1];
    expect(penaltySum, greaterThanOrEqualTo(1));

    final next = const RotateDealer()(afterPenalty);
    expect(next.dealerIndex, 1);
    expect(next.roundState.roundNumber, 2);
    expect(next.penaltyTotals, afterPenalty.penaltyTotals);
  });
}
