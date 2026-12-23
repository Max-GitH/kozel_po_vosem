import 'round_result.dart';

class PenaltyInput {
  const PenaltyInput({
    required this.loserTeam,
    required this.teamPoints,
    required this.praiseByTeam,
    required this.tookAnyTrick,
    this.isSixtySixty = false,
    this.dealerTeam = 0,
  });

  final int loserTeam;
  final int teamPoints;
  final int praiseByTeam;
  final bool tookAnyTrick;
  final bool isSixtySixty;
  final int dealerTeam;
}

int applyPenalty(PenaltyInput input) {
  if (input.loserTeam < 0 || input.loserTeam > 1) {
    throw RangeError.range(input.loserTeam, 0, 1, 'loserTeam');
  }
  if (input.praiseByTeam < 0 || input.praiseByTeam > 1) {
    throw RangeError.range(input.praiseByTeam, 0, 1, 'praiseByTeam');
  }
  if (input.dealerTeam < 0 || input.dealerTeam > 1) {
    throw RangeError.range(input.dealerTeam, 0, 1, 'dealerTeam');
  }

  if (input.isSixtySixty) {
    return 1;
  }

  if (!input.tookAnyTrick) {
    return 6;
  }

  final opponentPraised = input.praiseByTeam != input.loserTeam;
  if (hasSpas(input.teamPoints)) {
    return opponentPraised ? 1 : 2;
  }
  return opponentPraised ? 3 : 4;
}
