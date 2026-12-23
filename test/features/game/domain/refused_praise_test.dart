import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/deck.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/domain/services/dealer.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/apply_penalty.dart';

void main() {
  test('completeDeal Refused always attributes praise to chooser team (dealer+1)%2', () {
    final deck = Deck.standard();
    for (var dealer = 0; dealer < 4; dealer++) {
      final firstThree = dealFirstThree(deck, dealer);
      final result = completeDeal(firstThree, const Refused());
      final chooserTeam = ((dealer + 1) % 4) % 2;
      expect(result.praiseByTeam, chooserTeam);
      expect(result.praiseByTeam, isNot(dealer % 2));
    }
  });

  test('Refused + penalty semantics uses chooserTeam as praiseByTeam', () {
    // dealerIndex = 1 (dealerTeam = 1), chooserIndex = 2 (chooserTeam = 0)
    // Refused: praiseByTeam = 0 (opponent of dealer).
    // If team 1 (dealer's team) loses with spas -> praiseByTeam(0) != loserTeam(1) -> penalty 1.
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 1,
        teamPoints: [61, 59],
        trickCounts: [5, 3],
        praiseByTeam: 0,
      ),
      dealerIndex: 1,
    );
    final after = const ApplyPenalty()(state);
    expect(after.penaltyTotals, [0, 1]);

    // If team 0 (chooser's team) loses with spas -> praiseByTeam(0) == loserTeam(0) -> penalty 2.
    const state2 = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 1,
        teamPoints: [59, 61],
        trickCounts: [3, 5],
        praiseByTeam: 0,
      ),
      dealerIndex: 1,
    );
    final after2 = const ApplyPenalty()(state2);
    expect(after2.penaltyTotals, [2, 0]);
  });

  test('60:60 + Refused gives +1 to dealer team independent of praiseByTeam', () {
    // dealerIndex = 1 -> dealerTeam = 1; chooserTeam = 0
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 1,
        teamPoints: [60, 60],
        trickCounts: [4, 4],
        praiseByTeam: 0,
      ),
      dealerIndex: 1,
    );
    final after = const ApplyPenalty()(state);
    expect(after.penaltyTotals, [0, 1]);
  });
}
