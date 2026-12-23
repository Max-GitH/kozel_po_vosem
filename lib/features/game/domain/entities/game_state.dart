import 'player.dart';
import 'round_state.dart';

class GameState {
  const GameState({
    required this.players,
    required this.roundState,
  });

  final List<Player> players;
  final RoundState roundState;
}
