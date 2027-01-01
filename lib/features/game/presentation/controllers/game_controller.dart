import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import '../../domain/entities/deck.dart';
import '../../domain/entities/game_result.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/entities/round_result.dart';
import '../../domain/entities/suit.dart';
import '../../domain/entities/trump_choice.dart';
import '../../domain/services/trick_rules.dart';
import '../../domain/usecases/apply_penalty.dart';
import '../../domain/usecases/calculate_round_score.dart';
import '../../domain/usecases/complete_deal.dart';
import '../../domain/usecases/deal_first_three.dart';
import '../../domain/usecases/play_card.dart';
import '../../domain/usecases/resolve_trick.dart';
import '../../domain/usecases/rotate_dealer.dart';
import '../../domain/usecases/start_game.dart';

sealed class PlayResult {
  const PlayResult();
}

final class PlayOk extends PlayResult {
  const PlayOk();
}

final class PlayInvalid extends PlayResult {
  const PlayInvalid(this.reason);
  final String reason;
}

class GameController extends ChangeNotifier {
  GameController({
    this.botDelay = const Duration(milliseconds: 500),
    this.trickPause = const Duration(milliseconds: 800),
    this.roundPause = const Duration(milliseconds: 800),
    Random? random,
    Random? suitRandom,
  })  : _random = random ?? Random(),
        _suitRandom = suitRandom ?? random ?? Random();

  final Duration botDelay;
  final Duration trickPause;
  final Duration roundPause;
  final Random _random;
  final Random _suitRandom;

  (Suit, Suit) _teamA = (Suit.clubs, Suit.spades);
  (Suit, Suit) _teamB = (Suit.hearts, Suit.diamonds);

  GameState? _state;
  GameResult? _gameResult;
  RoundResult? _lastRoundResult;
  List<Card> _deck = const <Card>[];
  String? _message;
  int? _trickWinnerSeat;
  int _trickLeader = 0;
  int _token = 0;
  bool _waitingForPlayer = false;
  bool _disposed = false;

  GameState? get gameState => _state;
  GameResult? get gameResult => _gameResult;
  RoundResult? get lastRoundResult => _lastRoundResult;
  String? get message => _message;
  int? get trickWinnerSeat => _trickWinnerSeat;
  bool get isWaitingForPlayer => _waitingForPlayer;

  (Suit, Suit) get teamASuits => _teamA;
  (Suit, Suit) get teamBSuits => _teamB;

  void clearMessage() {
    if (_message != null) {
      _message = null;
      _notify();
    }
  }

  Future<void> startNewGame() async {
    _token++;
    _gameResult = null;
    _lastRoundResult = null;
    _message = null;
    _trickWinnerSeat = null;
    _waitingForPlayer = false;
    _state = const StartGame()(dealerIndex: 0);
    _assignTeamSuits();
    _notify();
    await startRound();
  }

  Future<void> restart() => startNewGame();

  void _assignTeamSuits() {
    final suits = List<Suit>.from(Suit.values);
    suits.shuffle(_suitRandom);
    _teamA = (suits[0], suits[1]);
    _teamB = (suits[2], suits[3]);
  }

  Future<void> startRound() async {
    final state = _state;
    if (state == null || state.isGameOver) return;
    final token = ++_token;
    _deck = Deck.shuffled(random: _random);
    _state = const DealFirstThree()(state, _deck);
    _waitingForPlayer = isPlayerTrumpChooser();
    _notify();
    if (!_waitingForPlayer) {
      unawaited(_botChooseTrump(token));
    }
  }

  Future<void> _botChooseTrump(int token) async {
    await _delay(botDelay);
    if (_disposed || token != _token) return;
    final state = _state;
    if (state == null || !needsTrumpChoice) return;
    final choices = <TrumpChoice>[
      const Declared(Suit.clubs),
      const Declared(Suit.spades),
      const Declared(Suit.hearts),
      const Declared(Suit.diamonds),
      const Refused(),
    ];
    final choice = choices[_random.nextInt(choices.length)];
    await applyTrumpChoice(choice);
  }

  bool get needsTrumpChoice {
    final state = _state;
    if (state == null) return false;
    final round = state.roundState;
    return round.trumpSuit == null &&
        round.remainingDeck.length == 20 &&
        round.hands[0].isNotEmpty;
  }

  bool isPlayerTrumpChooser() {
    final state = _state;
    if (state == null) return false;
    return state.roundState.trumpChooserIndex == 0;
  }

  Future<void> applyTrumpChoice(TrumpChoice choice) async {
    final state = _state;
    if (state == null || !needsTrumpChoice) return;
    final token = _token;
    _waitingForPlayer = false;
    _state = const CompleteDeal()(state, choice);
    _trickLeader = _state!.roundState.currentPlayerIndex ??
        (_state!.dealerIndex + 1) % 4;
    _notify();
    unawaited(_processNextTurns(token));
  }

  List<Card> getPlayerHand() {
    final hand = _state?.roundState.hands[0] ?? const <Card>[];
    final sorted = List<Card>.from(hand);
    sorted.sort((a, b) {
      final suitCmp = a.suit.index.compareTo(b.suit.index);
      if (suitCmp != 0) return suitCmp;
      return b.rank.suitStrength.compareTo(a.rank.suitStrength);
    });
    return sorted;
  }

  int getSeatHandCount(int seat) {
    if (seat < 0 || seat > 3) return 0;
    return _state?.roundState.hands[seat].length ?? 0;
  }

  Suit? getTrumpSuit() => _state?.roundState.trumpSuit;
  TrumpSource? getTrumpSource() => _state?.roundState.trumpSource;
  Card? getFlippedCard() => _state?.roundState.flippedCard;

  int getWhoseTurn() => _state?.roundState.currentPlayerIndex ?? 0;
  int getRoundNumber() => _state?.roundState.roundNumber ?? 0;
  int getDealerIndex() => _state?.roundState.dealerIndex ?? 0;
  int getTrumpChooserIndex() => _state?.roundState.trumpChooserIndex ?? 0;
  Suit? getLeadSuit() => _state?.roundState.leadSuit;

  (int, int) getPenaltyTotals() {
    final totals = _state?.penaltyTotals ?? const <int>[0, 0];
    return (totals[0], totals[1]);
  }

  (int, int) getRoundPoints() {
    final points = _state?.roundState.teamPoints ?? const <int>[0, 0];
    return (points[0], points[1]);
  }

  @visibleForTesting
  void debugSetPenaltyTotals(int teamA, int teamB) {
    final state = _state;
    if (state == null) return;
    _state = state.copyWith(penaltyTotals: <int>[teamA, teamB]);
    _notify();
  }

  List<({int seat, Card card})> getCurrentTrick() {
    final state = _state;
    if (state == null) return const <({int seat, Card card})>[];
    final plays = state.roundState.currentTrickPlays;
    return <({int seat, Card card})>[
      for (var i = 0; i < plays.length; i++)
        (seat: (_trickLeader + i) % 4, card: plays[i]),
    ];
  }

  bool isCardPlayable(Card card) {
    final state = _state;
    if (state == null) return false;
    final round = state.roundState;
    final trump = round.trumpSuit;
    if (trump == null) return false;
    final hand = round.hands[0];
    if (!hand.contains(card)) return false;
    return isValidPlay(hand, card, round.leadSuit, trump);
  }

  PlayResult playPlayerCard(Card card) {
    final state = _state;
    if (state == null || !_waitingForPlayer) {
      return const PlayInvalid('Сейчас не ваш ход');
    }
    final round = state.roundState;
    final hand = round.hands[0];
    if (!hand.contains(card)) {
      return const PlayInvalid('Карты нет в руке');
    }
    final trump = round.trumpSuit;
    if (trump == null) {
      return const PlayInvalid('Козырь не определён');
    }
    if (!isValidPlay(hand, card, round.leadSuit, trump)) {
      _message = 'Нужно ходить в масть';
      _notify();
      return const PlayInvalid('Нужно ходить в масть');
    }

    _message = null;
    _waitingForPlayer = false;
    final token = _token;
    _state = const PlayCard()(state, 0, card);
    _notify();

    if (_state!.roundState.currentTrickPlays.length == 4) {
      unawaited(_resolveTrickAndContinue(token));
    } else {
      unawaited(_processNextTurns(token));
    }
    return const PlayOk();
  }

  Future<void> _processNextTurns(int token) async {
    while (!_disposed && token == _token) {
      final state = _state;
      if (state == null || state.isGameOver) return;
      final round = state.roundState;
      if (round.trumpSuit == null) return;

      if (round.hands.every((h) => h.isEmpty)) {
        await _finishRound(token);
        return;
      }

      final p = round.currentPlayerIndex;
      if (p == null) return;

      if (p == 0) {
        _waitingForPlayer = true;
        _notify();
        return;
      }

      _waitingForPlayer = false;
      _notify();
      await _delay(botDelay);
      if (_disposed || token != _token) return;

      final current = _state;
      if (current == null) return;
      final currentRound = current.roundState;
      final hand = currentRound.hands[p];
      final trump = currentRound.trumpSuit;
      if (trump == null) return;
      final valid = hand
          .where((c) => isValidPlay(hand, c, currentRound.leadSuit, trump))
          .toList();
      if (valid.isEmpty) {
        throw StateError('Bot has no valid card to play');
      }
      final card = valid[_random.nextInt(valid.length)];
      _state = const PlayCard()(current, p, card);
      _notify();

      if (_state!.roundState.currentTrickPlays.length == 4) {
        await _resolveTrick(token);
        if (_disposed || token != _token) return;
        final after = _state;
        if (after == null || after.isGameOver) return;
        if (after.roundState.hands.every((h) => h.isEmpty)) {
          await _finishRound(token);
          return;
        }
      }
    }
  }

  Future<void> _resolveTrickAndContinue(int token) async {
    await _resolveTrick(token);
    if (_disposed || token != _token) return;
    final after = _state;
    if (after == null || after.isGameOver) return;
    if (after.roundState.hands.every((h) => h.isEmpty)) {
      await _finishRound(token);
      return;
    }
    await _processNextTurns(token);
  }

  Future<void> _resolveTrick(int token) async {
    final state = _state;
    if (state == null) return;
    final round = state.roundState;
    final leadSuit = round.leadSuit;
    final trumpSuit = round.trumpSuit;
    if (leadSuit == null || trumpSuit == null) return;

    final offset = resolveTrick(round.currentTrickPlays, leadSuit, trumpSuit);
    final winnerSeat = (_trickLeader + offset) % 4;
    _trickWinnerSeat = winnerSeat;
    _notify();

    await _delay(trickPause);
    if (_disposed || token != _token) return;

    _state = const ResolveTrick()(state, _trickLeader);
    _trickWinnerSeat = null;
    _trickLeader = _state!.roundState.currentPlayerIndex ?? winnerSeat;
    _notify();
  }

  Future<void> _finishRound(int token) async {
    final state = _state;
    if (state == null) return;
    final roundResult = const CalculateRoundScore()(state);
    _state = const ApplyPenalty()(state);
    _lastRoundResult = roundResult;
    _waitingForPlayer = false;
    _notify();

    await _delay(roundPause);
    if (_disposed || token != _token) return;
    _lastRoundResult = null;

    if (_state!.isGameOver) {
      _gameResult = buildGameResult(_state!);
      _notify();
      return;
    }

    _state = const RotateDealer()(_state!);
    _notify();
    await startRound();
  }

  Future<void> _delay(Duration duration) {
    if (duration == Duration.zero) return Future<void>.value();
    return Future<void>.delayed(duration);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _token++;
    super.dispose();
  }
}
