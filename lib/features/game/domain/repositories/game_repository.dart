import '../entities/game_state.dart';

abstract class GameRepository {
  Future<GameState> startGame({required List<String> playerNames});

  Future<void> saveState(GameState state);
}
