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

Future<void> _waitForPlayer(GameController c, {int maxSteps = 2000}) async {
  for (var i = 0; i < maxSteps; i++) {
    if (c.isWaitingForPlayer) return;
    if (c.gameResult != null) return;
    await Future<void>.delayed(Duration.zero);
  }
}

void _playPlayerTurn(GameController c) {
  for (final card in c.getPlayerHand()) {
    if (c.isCardPlayable(card)) {
      c.playPlayerCard(card);
      return;
    }
  }
}

class _RoundObs {
  int maxSum = 0;
  int maxUs = 0;
  int maxThey = 0;
}

Future<_RoundObs> _playOneRound(GameController c) async {
  final obs = _RoundObs();
  final startRound = c.getRoundNumber();
  void onChanged() {
    final (us, they) = c.getRoundPoints();
    final sum = us + they;
    if (sum > obs.maxSum) obs.maxSum = sum;
    if (us > obs.maxUs) obs.maxUs = us;
    if (they > obs.maxThey) obs.maxThey = they;
  }
  c.addListener(onChanged);
  try {
    for (var i = 0; i < 30000; i++) {
      await Future<void>.delayed(Duration.zero);
      if (c.gameResult != null) return obs;
      if (c.getRoundNumber() != startRound) return obs;
      if (c.needsTrumpChoice && c.isPlayerTrumpChooser()) {
        c.applyTrumpChoice(Declared(c.teamASuits.$1));
        continue;
      }
      if (c.needsTrumpChoice) continue;
      if (c.isWaitingForPlayer && c.getWhoseTurn() == 0) {
        _playPlayerTurn(c);
      }
    }
  } finally {
    c.removeListener(onChanged);
  }
  return obs;
}

void main() {
  test('getRoundPoints: до старта игры (0, 0)', () {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    expect(c.getRoundPoints(), (0, 0));
  });

  test('getRoundPoints: после старта игры (0, 0)', () async {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    await c.startNewGame();
    await _waitForPlayer(c);
    expect(c.getRoundPoints(), (0, 0));
  });

  test('Сумма очков по командам после 8 взяток = 120', () async {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    await c.startNewGame();
    await _waitForPlayer(c);
    final obs = await _playOneRound(c);
    expect(obs.maxSum, 120);
  });

  test('Очки растут у обеих команд по ходу раунда', () async {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    await c.startNewGame();
    await _waitForPlayer(c);
    final obs = await _playOneRound(c);
    expect(obs.maxUs, greaterThan(0));
    expect(obs.maxThey, greaterThan(0));
  });

  test('Сброс очков в (0, 0) в начале нового раунда', () async {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    await c.startNewGame();
    await _waitForPlayer(c);
    await _playOneRound(c);
    await _waitForPlayer(c);
    expect(c.getRoundPoints(), (0, 0));
  });

  test('restart сбрасывает очки раунда в (0, 0)', () async {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    await c.startNewGame();
    await _waitForPlayer(c);
    await _playOneRound(c);
    await c.restart();
    await _waitForPlayer(c);
    expect(c.getRoundPoints(), (0, 0));
  });

  test('startNewGame сбрасывает очки раунда в (0, 0)', () async {
    final c = _newController(seed: 1);
    addTearDown(c.dispose);
    await c.startNewGame();
    await _waitForPlayer(c);
    await _playOneRound(c);
    await c.startNewGame();
    await _waitForPlayer(c);
    expect(c.getRoundPoints(), (0, 0));
  });
}
