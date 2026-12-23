import '../entities/card.dart';
import '../entities/game_state.dart';
import '../entities/round_result.dart';
import '../entities/round_state.dart';
import '../services/trick_rules.dart';

class ResolveTrick {
  const ResolveTrick();

  GameState call(GameState state, int leaderIndex) {
    if (leaderIndex < 0 || leaderIndex > 3) {
      throw RangeError.range(leaderIndex, 0, 3, 'leaderIndex');
    }
    final round = state.roundState;
    if (round.currentTrickPlays.isEmpty) {
      throw StateError('No cards in current trick');
    }
    final trumpSuit = round.trumpSuit;
    final leadSuit = round.leadSuit;
    if (trumpSuit == null || leadSuit == null) {
      throw StateError('Trump or lead suit is not set');
    }

    final winnerOffset = resolveTrick(
      round.currentTrickPlays,
      leadSuit,
      trumpSuit,
    );
    final winnerIndex = (leaderIndex + winnerOffset) % 4;
    final points = pointsForTrick(round.currentTrickPlays);
    final winnerTeam = winnerIndex % 2;

    final newTeamPoints = List<int>.from(round.teamPoints);
    newTeamPoints[winnerTeam] += points;

    final newTrickCounts = List<int>.from(round.trickCounts);
    newTrickCounts[winnerTeam] += 1;

    final newRound = RoundState(
      roundNumber: round.roundNumber,
      dealerIndex: round.dealerIndex,
      hands: round.hands,
      remainingDeck: round.remainingDeck,
      trumpSuit: round.trumpSuit,
      trumpSource: round.trumpSource,
      flippedCard: round.flippedCard,
      praiseByTeam: round.praiseByTeam,
      currentTrickPlays: const <Card>[],
      leadSuit: null,
      teamPoints: newTeamPoints,
      trickCounts: newTrickCounts,
      currentPlayerIndex: winnerIndex,
    );

    return state.copyWith(roundState: newRound);
  }
}
