import 'card.dart';

int pointsForTrick(List<Card> cards) =>
    cards.fold<int>(0, (sum, card) => sum + card.points);

enum RoundOutcome { teamAWin, teamBWin, tie }

class RoundResult {
  const RoundResult({
    required this.teamAPoints,
    required this.teamBPoints,
    required this.outcome,
  });

  final int teamAPoints;
  final int teamBPoints;
  final RoundOutcome outcome;

  bool get isTie => outcome == RoundOutcome.tie;
  bool get teamAWon => outcome == RoundOutcome.teamAWin;
  bool get teamBWon => outcome == RoundOutcome.teamBWin;

  bool get isSixtySixty => teamAPoints == 60 && teamBPoints == 60;
}

bool hasSpas(int teamPoints) => teamPoints >= 31;

RoundResult calculateRoundResult(int teamAPoints, int teamBPoints) {
  if (teamAPoints < 0 || teamBPoints < 0) {
    throw ArgumentError('Team points must be non-negative');
  }
  if (teamAPoints + teamBPoints != 120) {
    throw ArgumentError(
      'Total points must be 120, got ${teamAPoints + teamBPoints}',
    );
  }

  if (teamAPoints == 60 && teamBPoints == 60) {
    return const RoundResult(
      teamAPoints: 60,
      teamBPoints: 60,
      outcome: RoundOutcome.tie,
    );
  }

  if (teamAPoints >= 61) {
    return RoundResult(
      teamAPoints: teamAPoints,
      teamBPoints: teamBPoints,
      outcome: RoundOutcome.teamAWin,
    );
  }

  if (teamBPoints >= 61) {
    return RoundResult(
      teamAPoints: teamAPoints,
      teamBPoints: teamBPoints,
      outcome: RoundOutcome.teamBWin,
    );
  }

  throw StateError('Unreachable round result');
}
