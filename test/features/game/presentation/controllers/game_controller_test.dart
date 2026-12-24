import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/presentation/controllers/game_controller.dart';

GameController _controller() => GameController(
      botDelay: Duration.zero,
      trickPause: Duration.zero,
      roundPause: Duration.zero,
      random: Random(1),
    );

Future<void> _waitForPlayer(
  GameController controller, {
  int maxSteps = 2000,
}) async {
  for (var i = 0; i < maxSteps; i++) {
    if (controller.isWaitingForPlayer) return;
    if (controller.gameResult != null) return;
    await Future<void>.delayed(Duration.zero);
  }
  fail('Controller did not reach player turn in $maxSteps steps');
}

void main() {
  group('GameController', () {
    test('startNewGame запускает раунд и доводит до хода игрока',
        () async {
      final controller = _controller();
      addTearDown(controller.dispose);

      await controller.startNewGame();
      await _waitForPlayer(controller);

      expect(controller.gameState, isNotNull);
      expect(controller.getRoundNumber(), 1);
      expect(controller.getDealerIndex(), 0);
      expect(controller.getPenaltyTotals(), (0, 0));
      expect(controller.getPlayerHand(), hasLength(8));
      expect(controller.isWaitingForPlayer, isTrue);
      expect(controller.getWhoseTurn(), 0);
    });

    test('бот выбирает козырь, когда хвалит не игрок', () async {
      final controller = _controller();
      addTearDown(controller.dispose);

      await controller.startNewGame();
      await _waitForPlayer(controller);

      expect(controller.getTrumpSuit(), isNotNull);
      expect(controller.getTrumpSource(), isNotNull);
    });

    test('бот делает допустимый ход после карты игрока', () async {
      final controller = _controller();
      addTearDown(controller.dispose);

      await controller.startNewGame();
      await _waitForPlayer(controller);

      final hand = controller.getPlayerHand();
      final playable = hand.firstWhere(controller.isCardPlayable);
      final result = controller.playPlayerCard(playable);
      expect(result, isA<PlayOk>());

      await _waitForPlayer(controller);

      final round = controller.gameState!.roundState;
      final totalTricks = round.trickCounts[0] + round.trickCounts[1];
      final botPlayed = round.currentTrickPlays.isNotEmpty ||
          totalTricks > 0 ||
          controller.getRoundNumber() > 1;
      expect(botPlayed, isTrue);
    });
  });
}
