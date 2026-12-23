import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/penalty.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_result.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';

void main() {
  test('pointsForTrick sums card points', () {
    const cards = <Card>[
      Card(suit: Suit.clubs, rank: Rank.ace),
      Card(suit: Suit.clubs, rank: Rank.ten),
      Card(suit: Suit.clubs, rank: Rank.king),
      Card(suit: Suit.clubs, rank: Rank.queen),
      Card(suit: Suit.clubs, rank: Rank.jack),
    ];
    expect(pointsForTrick(cards), 30);
  });

  test('calculateRoundResult validates 120, win, tie and 60:60', () {
    expect(() => calculateRoundResult(61, 60), throwsArgumentError);
    expect(calculateRoundResult(61, 59).outcome, RoundOutcome.teamAWin);
    expect(calculateRoundResult(59, 61).outcome, RoundOutcome.teamBWin);

    final tie = calculateRoundResult(60, 60);
    expect(tie.outcome, RoundOutcome.tie);
    expect(tie.isTie, isTrue);
    expect(tie.isSixtySixty, isTrue);

    expect(calculateRoundResult(61, 59).isSixtySixty, isFalse);
    expect(hasSpas(31), isTrue);
    expect(hasSpas(30), isFalse);
  });

  test('applyPenalty 60:60 returns +1 for dealer side', () {
    const input = PenaltyInput(
      loserTeam: 0,
      teamPoints: 60,
      praiseByTeam: 0,
      tookAnyTrick: true,
      isSixtySixty: true,
      dealerTeam: 1,
    );
    expect(applyPenalty(input), 1);
  });

  test('applyPenalty covers all 6 regular scenarios via praiseByTeam', () {
    // 6: did not take any trick (regardless of spas/praise)
    expect(
      applyPenalty(
        const PenaltyInput(
          loserTeam: 0,
          teamPoints: 40,
          praiseByTeam: 1,
          tookAnyTrick: false,
        ),
      ),
      6,
    );
    expect(
      applyPenalty(
        const PenaltyInput(
          loserTeam: 0,
          teamPoints: 20,
          praiseByTeam: 0,
          tookAnyTrick: false,
        ),
      ),
      6,
    );

    // 1: lost with spas, opponent praised (praiseByTeam != loserTeam)
    expect(
      applyPenalty(
        const PenaltyInput(
          loserTeam: 0,
          teamPoints: 31,
          praiseByTeam: 1,
          tookAnyTrick: true,
        ),
      ),
      1,
    );

    // 2: lost with spas, we praised (praiseByTeam == loserTeam)
    expect(
      applyPenalty(
        const PenaltyInput(
          loserTeam: 0,
          teamPoints: 31,
          praiseByTeam: 0,
          tookAnyTrick: true,
        ),
      ),
      2,
    );

    // 3: lost without spas, opponent praised
    expect(
      applyPenalty(
        const PenaltyInput(
          loserTeam: 1,
          teamPoints: 30,
          praiseByTeam: 0,
          tookAnyTrick: true,
        ),
      ),
      3,
    );

    // 4: lost without spas, we praised
    expect(
      applyPenalty(
        const PenaltyInput(
          loserTeam: 1,
          teamPoints: 30,
          praiseByTeam: 1,
          tookAnyTrick: true,
        ),
      ),
      4,
    );
  });

  test('applyPenalty validates team indices', () {
    expect(
      () => applyPenalty(
        const PenaltyInput(
          loserTeam: 2,
          teamPoints: 30,
          praiseByTeam: 0,
          tookAnyTrick: true,
        ),
      ),
      throwsRangeError,
    );
    expect(
      () => applyPenalty(
        const PenaltyInput(
          loserTeam: 0,
          teamPoints: 30,
          praiseByTeam: 2,
          tookAnyTrick: true,
        ),
      ),
      throwsRangeError,
    );
  });
}
