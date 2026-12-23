import 'trick.dart';

class RoundState {
  const RoundState({
    required this.roundNumber,
    this.currentTrick,
    this.scores = const {},
  });

  final int roundNumber;
  final Trick? currentTrick;
  final Map<String, int> scores;
}
