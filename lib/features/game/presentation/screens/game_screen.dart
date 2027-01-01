import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import '../../domain/entities/game_result.dart';
import '../../domain/entities/trump_choice.dart';
import '../controllers/game_controller.dart';
import '../widgets/hand_widget.dart';
import '../widgets/opponent_hand_widget.dart';
import '../widgets/penalty_sixes_widget.dart';
import '../widgets/praise_dialog.dart';
import '../widgets/round_points_pile_widget.dart';
import '../widgets/score_bar_widget.dart';
import '../widgets/trick_area_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.controller,
    this.autoStart = true,
  });

  final GameController? controller;
  final bool autoStart;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  late final bool _ownsController;
  bool _praiseOpen = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GameController();
    _controller.addListener(_onControllerChanged);
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.startNewGame();
      });
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (_praiseOpen) return;
    if (_controller.needsTrumpChoice && _controller.isPlayerTrumpChooser()) {
      _praiseOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) {
          _praiseOpen = false;
          return;
        }
        final choice = await showPraiseDialog(context);
        _praiseOpen = false;
        if (!mounted) return;
        await _controller.applyTrumpChoice(choice ?? const Refused());
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Козёл по-восемь'),
        actions: [
          IconButton(
            tooltip: 'Новая игра',
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.startNewGame(),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final state = _controller.gameState;
          if (state == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final result = _controller.gameResult;
          final message = _controller.message;

          return Stack(
            children: [
              Column(
                children: [
                  ScoreBarWidget(
                    roundNumber: _controller.getRoundNumber(),
                    teamPenalties: _controller.getPenaltyTotals(),
                    trumpSuit: _controller.getTrumpSuit(),
                    trumpSource: _controller.getTrumpSource(),
                    flippedCard: _controller.getFlippedCard(),
                    dealerSeat: _controller.getDealerIndex(),
                    trumpChooserSeat: _controller.getTrumpChooserIndex(),
                    dealerTeam: state.dealerTeam,
                  ),
                  if (message != null)
                    _MessageBanner(
                      text: message,
                      onDismiss: _controller.clearMessage,
                    ),
                  Expanded(child: _TableArea(controller: _controller)),
                  _PlayerArea(controller: _controller),
                ],
              ),
              if (result != null)
                _GameOverOverlay(
                  result: result,
                  onRestart: _controller.startNewGame,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.text, required this.onDismiss});

  final String text;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.orange.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16, color: Colors.deepOrange),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

class _TableArea extends StatelessWidget {
  const _TableArea({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final turn = controller.getWhoseTurn();
    final dealer = controller.getDealerIndex();
    final (ourPenalty, theirPenalty) = controller.getPenaltyTotals();
    final teamA = controller.teamASuits;
    final teamB = controller.teamBSuits;

    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 4),
            OpponentHandWidget(
              cardCount: controller.getSeatHandCount(2),
              label: 'Партнёр',
              isTurn: turn == 2,
              isDealer: dealer == 2,
              axis: Axis.horizontal,
            ),
            Expanded(
              child: Row(
                children: [
                  OpponentHandWidget(
                    cardCount: controller.getSeatHandCount(1),
                    label: 'Соперник',
                    isTurn: turn == 1,
                    isDealer: dealer == 1,
                    axis: Axis.vertical,
                  ),
                  Expanded(
                    child: Center(
                      child: TrickAreaWidget(
                        plays: controller.getCurrentTrick(),
                        winnerSeat: controller.trickWinnerSeat,
                      ),
                    ),
                  ),
                  OpponentHandWidget(
                    cardCount: controller.getSeatHandCount(3),
                    label: 'Соперник',
                    isTurn: turn == 3,
                    isDealer: dealer == 3,
                    axis: Axis.vertical,
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 8,
          top: 8,
          child: PenaltySixesWidget(
            key: const ValueKey('field-sixes-they'),
            penalty: theirPenalty,
            suit1: teamB.$1,
            suit2: teamB.$2,
            cardWidth: 42,
            cardHeight: 58,
            stackOffset: 8,
            stacked: true,
            label: 'Они',
          ),
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: PenaltySixesWidget(
            key: const ValueKey('field-sixes-us'),
            penalty: ourPenalty,
            suit1: teamA.$1,
            suit2: teamA.$2,
            cardWidth: 42,
            cardHeight: 58,
            stackOffset: 8,
            stacked: true,
            label: 'Мы',
          ),
        ),
      ],
    );
  }
}

class _PlayerArea extends StatelessWidget {
  const _PlayerArea({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final isMyTurn = controller.isWaitingForPlayer &&
        !controller.needsTrumpChoice &&
        controller.getWhoseTurn() == 0;

    return Container(
      color: Colors.green.shade900,
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Вы',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isMyTurn) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'ваш ход',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: RoundPointsPileWidget(
                  key: const ValueKey('round-points-us'),
                  points: controller.getRoundPoints().$1,
                  label: 'Мы',
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: RoundPointsPileWidget(
                  key: const ValueKey('round-points-they'),
                  points: controller.getRoundPoints().$2,
                  label: 'Они',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          HandWidget(
            cards: controller.getPlayerHand(),
            trumpSuit: controller.getTrumpSuit(),
            isPlayable: controller.isCardPlayable,
            onCardTap: (Card card) {
              controller.playPlayerCard(card);
            },
            enabled: isMyTurn,
          ),
        ],
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({required this.result, required this.onRestart});

  final GameResult result;
  final VoidCallback onRestart;

  String _teamName(int team) => team == 0 ? 'Мы' : 'Они';

  @override
  Widget build(BuildContext context) {
    final winner = _teamName(result.winnerTeam);
    final loser = _teamName(result.loserTeam);
    final penalties = result.finalPenalties;

    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black54,
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Игра окончена',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Победила команда: $winner',
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text(
                    'Проиграла команда: $loser',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Штрафы: Мы ${penalties.isNotEmpty ? penalties[0] : 0} — '
                    'Они ${penalties.length > 1 ? penalties[1] : 0}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    'Раундов: ${result.roundsPlayed}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRestart,
                    child: const Text('Новая игра'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
