import 'round_result.dart';

enum PraiseBy { opponent, us }

class PenaltyInput {
  const PenaltyInput({
    required this.lostTeam,
    required this.teamPoints,
    required this.praiseBy,
    required this.tookAnyTrick,
  });

  final int lostTeam;
  final int teamPoints;
  final PraiseBy praiseBy;
  final bool tookAnyTrick;
}

int applyPenalty(PenaltyInput input) {
  if (input.lostTeam < 0 || input.lostTeam > 1) {
    throw RangeError.range(input.lostTeam, 0, 1, 'lostTeam');
  }

  if (!input.tookAnyTrick) {
    return 6;
  }

  if (hasSpas(input.teamPoints)) {
    return input.praiseBy == PraiseBy.opponent ? 1 : 2;
  }

  return input.praiseBy == PraiseBy.opponent ? 3 : 4;
}
