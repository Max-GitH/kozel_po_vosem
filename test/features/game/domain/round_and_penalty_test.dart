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

  test('calculateRoundResult validates total 120 and handles win/tie', () {
    expect(() => calculateRoundResult(61, 60), throwsArgumentError);
    expect(calculateRoundResult(61, 59).outcome, RoundOutcome.teamAWin);
    expect(calculateRoundResult(59, 61).outcome, RoundOutcome.teamBWin);

    final tie = calculateRoundResult(60, 60);
    expect(tie.outcome, RoundOutcome.tie);
    expect(tie.isTie, isTrue);

    expect(hasSpas(31), isTrue);
    expect(hasSpas(30), isFalse);
  });

  test('applyPenalty covers all scenarios', () {
    expect(
      applyPenalty(
        const PenaltyInput(
          lostTeam: 0,
          teamPoints: 40,
          praiseBy: PraiseBy.opponent,
          tookAnyTrick: false,
        ),
      ),
      6,
    );
    expect(
      applyPenalty(
        const PenaltyInput(
          lostTeam: 0,
          teamPoints: 20,
          praiseBy: PraiseBy.us,
          tookAnyTrick: false,
        ),
      ),
      6,
    );
    expect(
      applyPenalty(
        const PenaltyInput(
          lostTeam: 0,
          teamPoints: 31,
          praiseBy: PraiseBy.opponent,
          tookAnyTrick: true,
        ),
      ),
      1,
    );
    expect(
      applyPenalty(
        const PenaltyInput(
          lostTeam: 0,
          teamPoints: 31,
          praiseBy: PraiseBy.us,
          tookAnyTrick: true,
        ),
      ),
      2,
    );
    expect(
      applyPenalty(
        const PenaltyInput(
          lostTeam: 0,
          teamPoints: 30,
          praiseBy: PraiseBy.opponent,
          tookAnyTrick: true,
        ),
      ),
      3,
    );
    expect(
      applyPenalty(
        const PenaltyInput(
          lostTeam: 0,
          teamPoints: 30,
          praiseBy: PraiseBy.us,
          tookAnyTrick: true,
        ),
      ),
      4,
    );
  });
}
