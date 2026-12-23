import '../entities/game_state.dart';
import '../entities/penalty.dart';
import 'calculate_round_score.dart';

class PenaltyDecision {
  const PenaltyDecision({
    required this.teamIndex,
    required this.penalty,
  });

  final int teamIndex;
  final int penalty;
}

PenaltyDecision decidePenalty(GameState state) {
  final result = const CalculateRoundScore()(state);
  final round = state.roundState;
  final dealerTeam = state.dealerIndex % 2;

  if (result.isSixtySixty) {
    return PenaltyDecision(teamIndex: dealerTeam, penalty: 1);
  }

  final loserTeam = result.teamBWon ? 0 : 1;
  final loserPoints =
      loserTeam == 0 ? result.teamAPoints : result.teamBPoints;
  final loserTricks =
      loserTeam == 0 ? round.trickCounts[0] : round.trickCounts[1];
  final praiseByTeam = round.praiseByTeam;
  if (praiseByTeam == null) {
    throw StateError('praiseByTeam must be set before applying penalty');
  }

  final penalty = applyPenalty(
    PenaltyInput(
      loserTeam: loserTeam,
      teamPoints: loserPoints,
      praiseByTeam: praiseByTeam,
      tookAnyTrick: loserTricks > 0,
      isSixtySixty: false,
      dealerTeam: dealerTeam,
    ),
  );
  return PenaltyDecision(teamIndex: loserTeam, penalty: penalty);
}

class ApplyPenalty {
  const ApplyPenalty();

  GameState call(GameState state) {
    final decision = decidePenalty(state);
    return state.applyPenalty(decision.teamIndex, decision.penalty);
  }
}
