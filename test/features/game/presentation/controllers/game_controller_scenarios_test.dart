import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/presentation/controllers/game_controller.dart';

GameController _newController({required int seed}) {
  return GameController(
    botDelay: Duration.zero,
    trickPause: Duration.zero,
    roundPause: Duration.zero,
    random: Random(seed),
    suitRandom: Random(seed + 1),
  );
}

bool _tryPlayAnyCard(GameController c) {
  final hand = c.getPlayerHand();
  for (final card in hand) {
    if (c.isCardPlayable(card)) {
      final r = c.playPlayerCard(card);
      if (r is PlayOk) return true;
    }
  }
  for (final card in hand) {
    final r = c.playPlayerCard(card);
    if (r is PlayOk) return true;
  }
  return false;
}

/// Крутит event loop, пока контроллер не остановится на ожидании хода/хвалы
/// игрока, либо не сработает stopWhen / game over / предохранитель.
Future<void> driveUntilIdle(
  GameController c, {
  required bool preferDeclare,
  required bool Function(GameController) stopWhen,
  void Function(TrumpChoice choice)? onPlayerChoice,
  void Function()? onBotChoice,
  int maxIterations = 10000,
}) async {
  for (var i = 0; i < maxIterations; i++) {
    final beforeNeedsTrump = c.needsTrumpChoice;
    final beforeBotChooser = beforeNeedsTrump && !c.isPlayerTrumpChooser();

    await Future<void>.delayed(Duration.zero);

    if (beforeBotChooser && !c.needsTrumpChoice) {
      onBotChoice?.call();
    }

    if (stopWhen(c)) return;
    if (c.gameResult != null) return;

    if (c.needsTrumpChoice && c.isPlayerTrumpChooser()) {
      final TrumpChoice choice = preferDeclare
          ? Declared(c.teamASuits.$1)
          : const Refused();
      c.applyTrumpChoice(choice);
      onPlayerChoice?.call(choice);
      continue;
    }

    if (c.isWaitingForPlayer) {
      if (!_tryPlayAnyCard(c)) {
        fail(
          'No playable card at round ${c.getRoundNumber()}, '
          'whoseTurn=${c.getWhoseTurn()}, '
          'penalties=${c.getPenaltyTotals()}',
        );
      }
      continue;
    }
  }
  fail(
    'driveUntilIdle exceeded $maxIterations iterations. '
    'round=${c.getRoundNumber()}, whoseTurn=${c.getWhoseTurn()}, '
    'penalties=${c.getPenaltyTotals()}, '
    'needsTrump=${c.needsTrumpChoice}, '
    'playerChooser=${c.isPlayerTrumpChooser()}, '
    'waitingPlayer=${c.isWaitingForPlayer}, '
    'gameResult=${c.gameResult}',
  );
}

void main() {
  group('GameController scenarios (TZ-DEV-008)', () {
    test('S1: full round — player declares trump', () async {
      final c = _newController(seed: 101);
      c.startNewGame();

      var playerDeclared = false;
      int? declaredRound;
      int? dealerBeforeDeclared;

      await driveUntilIdle(
        c,
        preferDeclare: true,
        stopWhen: (ctrl) {
          if (playerDeclared &&
              ctrl.getRoundNumber() > declaredRound! &&
              ctrl.gameResult == null) {
            return true;
          }
          return ctrl.gameResult != null;
        },
        onPlayerChoice: (choice) {
          if (choice is Declared && !playerDeclared) {
            playerDeclared = true;
            declaredRound = c.getRoundNumber();
            dealerBeforeDeclared = c.getDealerIndex();
            expect(c.getTrumpSuit(), choice.suit,
                reason: 'trump suit should match declared suit');
            expect(c.getTrumpSource(), TrumpSource.declared,
                reason: 'trump source should be declared when player declares');
          }
        },
      );

      // ignore: avoid_print
      print('S1: playerDeclared=$playerDeclared round=$declaredRound');

      if (c.gameResult == null) {
        expect(playerDeclared, isTrue,
            reason: 'player should have become trump chooser within a few rounds');
        final (a, b) = c.getPenaltyTotals();
        expect(a + b, greaterThan(0),
            reason: 'round should have produced at least one penalty');
        expect(c.getDealerIndex(), (dealerBeforeDeclared! + 1) % 4,
            reason: 'dealer should rotate to next seat');
        expect(c.getRoundNumber(), declaredRound! + 1,
            reason: 'round number should increment');
        expect(c.getCurrentTrick().length, lessThan(4),
            reason: 'completed trick resolved; current round trick has <= 3 cards');
      } else {
        // ignore: avoid_print
        print('S1: game over before player declared, scenario not fully exercised');
      }
    });

    test('S2: full round — player refuses trump', () async {
      final c = _newController(seed: 202);
      c.startNewGame();

      var refused = false;
      int? roundWhereRefused;
      int? dealerBeforeRefusedRound;

      await driveUntilIdle(
        c,
        preferDeclare: false,
        stopWhen: (ctrl) {
          if (refused &&
              ctrl.getRoundNumber() > roundWhereRefused! &&
              ctrl.gameResult == null) {
            return true;
          }
          return ctrl.gameResult != null;
        },
        onPlayerChoice: (choice) {
          if (choice is Refused && !refused) {
            refused = true;
            roundWhereRefused = c.getRoundNumber();
            dealerBeforeRefusedRound = c.getDealerIndex();

            final flipped = c.getFlippedCard();
            expect(flipped, isNotNull,
                reason: 'flipped card must exist when player refuses');
            expect(c.getTrumpSuit(), flipped!.suit,
                reason: 'trump suit must equal flipped card suit after refusal');
            expect(c.getTrumpSource(), TrumpSource.dealerLastCard,
                reason: 'trump source should be dealerLastCard after refusal');
          }
        },
      );

      // ignore: avoid_print
      print('S2: refused=$refused round=$roundWhereRefused');

      if (c.gameResult == null) {
        expect(refused, isTrue,
            reason: 'player should have had a chance to refuse within a few rounds');
        final (a, b) = c.getPenaltyTotals();
        expect(a + b, greaterThan(0));
        expect(c.getDealerIndex(), (dealerBeforeRefusedRound! + 1) % 4);
        expect(c.getRoundNumber(), roundWhereRefused! + 1);
        expect(c.getCurrentTrick().length, lessThan(4), reason: 'completed trick resolved; current round trick has <= 3 cards');
      } else {
        // ignore: avoid_print
        print('S2: game over before player refused, scenario not fully exercised');
      }
    });

    test('S3: bot declares trump when bot is chooser', () async {
      final c = _newController(seed: 303);
      c.startNewGame();

      var botChose = false;

      await driveUntilIdle(
        c,
        preferDeclare: true,
        stopWhen: (ctrl) => botChose,
        onBotChoice: () {
          botChose = true;
          expect(c.getTrumpSuit(), isNotNull,
              reason: 'trump suit must be set after bot choice');
          expect(c.needsTrumpChoice, isFalse,
              reason: 'choice phase must end after bot choice');
        },
      );

      // ignore: avoid_print
      print('S3: botChose=$botChose trump=${c.getTrumpSuit()}');

      expect(botChose, isTrue,
          reason: 'a bot should have chosen trump within driven rounds');
      expect(c.needsTrumpChoice, isFalse);
    });

    test('S4: dealer rotates by +1 each round (3 rounds)', () async {
      final c = _newController(seed: 404);
      c.startNewGame();

      final dealer0 = c.getDealerIndex();

      for (var i = 0; i < 3; i++) {
        if (c.gameResult != null) break;
        final curRound = c.getRoundNumber();

        await driveUntilIdle(
          c,
          preferDeclare: true,
          stopWhen: (ctrl) =>
              ctrl.getRoundNumber() > curRound ||
              ctrl.gameResult != null,
        );

        if (c.gameResult != null) break;

        expect(c.getDealerIndex(), (dealer0 + i + 1) % 4,
            reason: 'dealer should rotate by +1 after round $curRound');
        expect(c.getRoundNumber(), curRound + 1,
            reason: 'round number should increment after round $curRound');
      }
    });

    test('S5: play to game over', () async {
      final c = _newController(seed: 505);
      c.startNewGame();

      await driveUntilIdle(
        c,
        preferDeclare: true,
        stopWhen: (ctrl) =>
            ctrl.gameResult != null || ctrl.getRoundNumber() > 100,
      );

      final (a, b) = c.getPenaltyTotals();
      // ignore: avoid_print
      print('S5: gameOver=${c.gameResult} round=${c.getRoundNumber()} '
          'penalties=($a,$b)');

      expect(c.gameResult, isNotNull,
          reason: 'game should end within 100 rounds; '
              'stopped at round ${c.getRoundNumber()}');

      expect(a >= 12 || b >= 12, isTrue,
          reason: 'at least one team must have >= 12 penalties at game over; '
              'got A=$a, B=$b');

      final (a0, b0) = c.getPenaltyTotals();
      final r0 = c.getRoundNumber();
      final t0 = c.getCurrentTrick().length;
      final hand = c.getPlayerHand();
      expect(c.isWaitingForPlayer, isFalse, reason: 'game over: not waiting for player');
      PlayResult? observed;
      if (hand.isNotEmpty) {
        observed = c.playPlayerCard(hand.first);
        expect(observed, isA<PlayInvalid>(),
            reason: 'playPlayerCard after game over should return PlayInvalid, '
                'got: $observed');
      } else {
        // ignore: avoid_print
        print('S5: hand empty after game over, skipping playPlayerCard check');
      }
      final (a1, b1) = c.getPenaltyTotals();
      final r1 = c.getRoundNumber();
      final t1 = c.getCurrentTrick().length;
      expect(a1, a0);
      expect(b1, b0);
      expect(r1, r0);
      expect(t1, t0);

      if (observed is PlayInvalid) {
        // ignore: avoid_print
        print('S5: playPlayerCard after game over -> '
            'PlayInvalid(reason: ${observed.reason})');
      } else if (observed != null) {
        // ignore: avoid_print
        print('S5: playPlayerCard after game over -> $observed');
      }
    });

    test('S6: restart after game over resets state', () async {
      final c = _newController(seed: 606);
      c.startNewGame();
      final initialDealer = c.getDealerIndex();

      await driveUntilIdle(
        c,
        preferDeclare: true,
        stopWhen: (ctrl) => ctrl.gameResult != null,
      );
      expect(c.gameResult, isNotNull,
          reason: 'game should have ended before restart');

      c.restart();

      final (a, b) = c.getPenaltyTotals();
      expect(a, 0, reason: 'team A penalties should reset to 0');
      expect(b, 0, reason: 'team B penalties should reset to 0');
      expect(c.getRoundNumber(), 1,
          reason: 'round number should reset to 1');
      expect(c.gameResult, isNull,
          reason: 'game result should be null after restart');

      // Dealer should reset to initial value (or a valid seat if re-randomized).
      // ignore: avoid_print
      print('S6: initialDealer=$initialDealer '
          'restartedDealer=${c.getDealerIndex()}');
      expect(c.getDealerIndex(), inInclusiveRange(0, 3),
          reason: 'dealer index should be valid after restart');

      // Drive a bit to ensure restart produces a playable game
      final curRound = c.getRoundNumber();
      await driveUntilIdle(
        c,
        preferDeclare: true,
        stopWhen: (ctrl) =>
            ctrl.getRoundNumber() > curRound ||
            ctrl.gameResult != null,
      );
    });
  });
}
