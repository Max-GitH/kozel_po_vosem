import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/player.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_state.dart';

void main() {
  test('penalty totals accumulate and isGameOver at 12', () {
    const base = GameState(
      players: <Player>[],
      roundState: RoundState(roundNumber: 1),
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
      players: <Player>[],
      roundState: RoundState(roundNumber: 1),
    );
    expect(base.dealerIndex, 0);
    expect(base.dealerTeam, 0);

    const dealer1 = GameState(
      players: <Player>[],
      roundState: RoundState(roundNumber: 1),
      dealerIndex: 1,
    );
    expect(dealer1.dealerTeam, 1);
  });
}
