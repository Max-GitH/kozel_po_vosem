import '../../domain/entities/game_state.dart';
import '../../domain/entities/round_state.dart';
import '../../domain/repositories/game_repository.dart';

/// Заглушка реализации репозитория (см. TZ-DEV-001).
class GameRepositoryImpl implements GameRepository {
  const GameRepositoryImpl();

  @override
  Future<GameState> startGame({required List<String> playerNames}) async {
    return const GameState(
      roundState: RoundState(roundNumber: 1, dealerIndex: 0),
    );
  }

  @override
  Future<void> saveState(GameState state) async {
    // TODO(data): сохранение состояния.
  }
}
