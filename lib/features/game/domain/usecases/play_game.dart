import '../entities/game_result.dart';
import '../entities/game_state.dart';
import 'play_round.dart';

class PlayGame {
  const PlayGame({this.maxRounds = 100});

  final int maxRounds;

  GameResult call(
    GameState initialState,
    RoundInput Function(int roundIndex) inputProvider,
  ) {
    if (initialState.isGameOver) {
      return buildGameResult(initialState);
    }

    var state = initialState;
    var rounds = 0;

    while (!state.isGameOver) {
      if (rounds >= maxRounds) {
        throw StateError('Game did not finish within $maxRounds rounds');
      }
      final input = inputProvider(rounds);
      final outcome = const PlayRound()(state, input);
      state = outcome.state;
      rounds++;
      if (outcome.isGameOver) {
        return outcome.gameResult!;
      }
    }
    return buildGameResult(state);
  }
}
