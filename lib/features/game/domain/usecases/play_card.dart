import '../entities/card.dart';
import '../entities/game_state.dart';
import '../entities/player.dart';

class PlayCard {
  const PlayCard();

  GameState call(GameState state, Player player, Card card) {
    // TODO(domain): проверить легальность хода и обновить состояние.
    return state;
  }
}
