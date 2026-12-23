import '../entities/game_state.dart';
import '../repositories/game_repository.dart';

class StartGame {
  const StartGame(this._repository);

  final GameRepository _repository;

  Future<GameState> call({required List<String> playerNames}) =>
      _repository.startGame(playerNames: playerNames);
}
