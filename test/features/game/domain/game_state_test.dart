import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_state.dart';

void main() {
  test('penalty totals accumulate and isGameOver at 12', () {
    const base = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
      penaltyTotals: <int>[0, 0],
      dealerIndex: 0,
    );

    final afterOne = base.applyPenalty(0, 1);
    expect(afterOne.penaltyTotals, <int>[1, 0]);
    expect(base.penaltyTotals, <int>[0, 0]);

    final afterThree = afterOne.applyPenalty(0, 2);
    expect(afterThree.penaltyTotals, <int>[3, 0]);
    expect(afterThree.isGameOver, isFalse);

    final lost = base.applyPenalty(1, 12);
    expect(lost.isGameOver, isTrue);
  });

  test('dealerTeam alternates by dealer index', () {
    const base = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
    );
    expect(base.dealerIndex, 0);
    expect(base.dealerTeam, 0);

    const dealer1 = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 1),
      dealerIndex: 1,
    );
    expect(dealer1.dealerTeam, 1);
  });

  test('applyPenalty validates arguments', () {
    const base = GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
    );
    expect(() => base.applyPenalty(2, 1), throwsRangeError);
    expect(() => base.applyPenalty(-1, 1), throwsRangeError);
    expect(() => base.applyPenalty(0, -1), throwsArgumentError);
  });
}
