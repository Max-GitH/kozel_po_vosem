import '../../domain/entities/game_state.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/round_state.dart';
import '../../domain/repositories/game_repository.dart';

/// Заглушка реализации репозитория (см. TZ-DEV-001).
class GameRepositoryImpl implements GameRepository {
  const GameRepositoryImpl();

  @override
  Future<GameState> startGame({required List<String> playerNames}) async {
    final players = <Player>[
      for (var i = 0; i < playerNames.length; i++)
        Player(id: 'p${i + 1}', name: playerNames[i]),
    ];
    return GameState(
      players: players,
      roundState: const RoundState(roundNumber: 1),
    );
  }

  @override
  Future<void> saveState(GameState state) async {
    // TODO(data): сохранение состояния.
  }
}
