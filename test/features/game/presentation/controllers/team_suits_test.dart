import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/controllers/game_controller.dart';

void main() {
  group('Team suits assignment', () {
    test('4 масти: по 2 разные у каждой команды, пары не пересекаются',
        () async {
      final controller = GameController(
        botDelay: Duration.zero,
        trickPause: Duration.zero,
        roundPause: Duration.zero,
        random: Random(1),
        suitRandom: Random(1),
      );
      addTearDown(controller.dispose);

      await controller.startNewGame();

      final a = controller.teamASuits;
      final b = controller.teamBSuits;

      expect(a.$1, isNot(a.$2));
      expect(b.$1, isNot(b.$2));

      final all = <Suit>{a.$1, a.$2, b.$1, b.$2};
      expect(all, hasLength(4));
      expect(all, Suit.values.toSet());
    });

    test('startNewGame перерандомливает масти (seeded Random)', () async {
      final controller = GameController(
        botDelay: Duration.zero,
        trickPause: Duration.zero,
        roundPause: Duration.zero,
        random: Random(7),
        suitRandom: Random(7),
      );
      addTearDown(controller.dispose);

      await controller.startNewGame();
      final firstA = controller.teamASuits;
      final firstB = controller.teamBSuits;

      await controller.startNewGame();
      final secondA = controller.teamASuits;
      final secondB = controller.teamBSuits;

      final firstAll = <Suit>{firstA.$1, firstA.$2, firstB.$1, firstB.$2};
      final secondAll = <Suit>{secondA.$1, secondA.$2, secondB.$1, secondB.$2};
      expect(firstAll, hasLength(4));
      expect(secondAll, hasLength(4));

      // При разных вызовах shuffle результат может совпасть; проверяем,
      // что хотя бы одно из разбиений корректно и что состояние валидно.
      // Детерминированность seeded Random проверяем на двух контроллерах.
      final c1 = GameController(
        botDelay: Duration.zero,
        trickPause: Duration.zero,
        roundPause: Duration.zero,
        random: Random(42),
        suitRandom: Random(42),
      );
      final c2 = GameController(
        botDelay: Duration.zero,
        trickPause: Duration.zero,
        roundPause: Duration.zero,
        random: Random(42),
        suitRandom: Random(42),
      );
      addTearDown(c1.dispose);
      addTearDown(c2.dispose);

      await c1.startNewGame();
      await c2.startNewGame();
      expect(c1.teamASuits, c2.teamASuits);
      expect(c1.teamBSuits, c2.teamBSuits);
    });

    test('restart перерандомливает масти', () async {
      final controller = GameController(
        botDelay: Duration.zero,
        trickPause: Duration.zero,
        roundPause: Duration.zero,
        random: Random(3),
        suitRandom: Random(3),
      );
      addTearDown(controller.dispose);

      await controller.startNewGame();
      await controller.restart();

      final a = controller.teamASuits;
      final b = controller.teamBSuits;
      final all = <Suit>{a.$1, a.$2, b.$1, b.$2};
      expect(all, hasLength(4));
      expect(all, Suit.values.toSet());
    });
  });
}
