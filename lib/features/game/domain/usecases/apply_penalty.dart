import '../entities/game_state.dart';
import '../entities/penalty.dart';
import 'calculate_round_score.dart';

class ApplyPenalty {
  const ApplyPenalty();

  GameState call(GameState state) {
    final result = const CalculateRoundScore()(state);
    final round = state.roundState;
    final dealerTeam = state.dealerIndex % 2;

    if (result.isSixtySixty) {
      return state.applyPenalty(dealerTeam, 1);
    }

    final loserTeam = result.teamBWon ? 0 : 1;
    final loserPoints =
        loserTeam == 0 ? result.teamAPoints : result.teamBPoints;
    final loserTricks =
        loserTeam == 0 ? round.trickCounts[0] : round.trickCounts[1];
    final praiseByTeam = round.praiseByTeam ?? dealerTeam;

    final penalty = applyPenalty(
      PenaltyInput(
        loserTeam: loserTeam,
        teamPoints: loserPoints,
        praiseByTeam: praiseByTeam,
        tookAnyTrick: loserTricks > 0,
        isSixtySixty: result.isSixtySixty,
        dealerTeam: dealerTeam,
      ),
    );
    return state.applyPenalty(loserTeam, penalty);
  }
}
