import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import '../../domain/entities/suit.dart';
import '../../domain/entities/trump_choice.dart';
import 'card_widget.dart';
import 'penalty_sixes_widget.dart';

/// Верхняя панель: раунд, штрафы (+ шестёрки), козырь, раздающий.
class ScoreBarWidget extends StatelessWidget {
  const ScoreBarWidget({
    super.key,
    required this.roundNumber,
    required this.teamPenalties,
    required this.trumpSuit,
    this.trumpSource,
    this.flippedCard,
    this.dealerSeat,
    this.trumpChooserSeat,
    this.dealerTeam,
    this.teamASuits,
    this.teamBSuits,
  });

  final int roundNumber;

  /// [штрафы команды 0 (Мы), штрафы команды 1 (Они)].
  final (int, int) teamPenalties;

  final Suit? trumpSuit;
  final TrumpSource? trumpSource;
  final Card? flippedCard;
  final int? dealerSeat;
  final int? trumpChooserSeat;
  final int? dealerTeam;
  final (Suit, Suit)? teamASuits;
  final (Suit, Suit)? teamBSuits;

  String _teamLabel(int team) => team == 0 ? 'Мы' : 'Они';

  String _seatLabel(int? seat) {
    switch (seat) {
      case 0:
        return 'Вы';
      case 1:
        return 'Соперник';
      case 2:
        return 'Партнёр';
      case 3:
        return 'Соперник';
      default:
        return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    final (ourPenalty, theirPenalty) = teamPenalties;
    final trump = trumpSuit;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade800,
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Chip(
                  icon: Icons.casino_outlined,
                  label: 'Раунд $roundNumber',
                ),
                const SizedBox(width: 6),
                _Chip(
                  icon: Icons.person_outline,
                  label: 'Раздаёт: ${_seatLabel(dealerSeat)}'
                      '${dealerTeam != null ? ' (${_teamLabel(dealerTeam!)})' : ''}',
                ),
                const SizedBox(width: 6),
                _Chip(
                  icon: Icons.volunteer_activism_outlined,
                  label: 'Хвалит: ${_seatLabel(trumpChooserSeat)}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TeamScoreBlock(
                        label: _teamLabel(0),
                        value: ourPenalty,
                        highlight: ourPenalty >= 12,
                        suits: teamASuits,
                      ),
                      const SizedBox(width: 6),
                      _TeamScoreBlock(
                        label: _teamLabel(1),
                        value: theirPenalty,
                        highlight: theirPenalty >= 12,
                        suits: teamBSuits,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _TrumpBox(
                trumpSuit: trump,
                trumpSource: trumpSource,
                flippedCard: flippedCard,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamScoreBlock extends StatelessWidget {
  const _TeamScoreBlock({
    required this.label,
    required this.value,
    required this.highlight,
    required this.suits,
  });

  final String label;
  final int value;
  final bool highlight;
  final (Suit, Suit)? suits;

  @override
  Widget build(BuildContext context) {
    final pair = suits;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PenaltyBox(label: label, value: value, highlight: highlight),
        if (pair != null) ...[
          const SizedBox(width: 3),
          PenaltySixesWidget(
            penalty: value,
            suit1: pair.$1,
            suit2: pair.$2,
            cardWidth: 21,
            cardHeight: 30,
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PenaltyBox extends StatelessWidget {
  const _PenaltyBox({
    required this.label,
    required this.value,
    required this.highlight,
  });

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final extra = value > 12 ? ' (+${value - 12})' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: highlight ? Colors.red.shade700 : Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: highlight ? Colors.red.shade900 : Colors.black26,
          width: highlight ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              color: highlight ? Colors.white : Colors.black87,
              fontSize: 11,
            ),
          ),
          Text(
            '$value$extra',
            style: TextStyle(
              color: highlight ? Colors.white : Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrumpBox extends StatelessWidget {
  const _TrumpBox({
    required this.trumpSuit,
    required this.trumpSource,
    required this.flippedCard,
  });

  final Suit? trumpSuit;
  final TrumpSource? trumpSource;
  final Card? flippedCard;

  @override
  Widget build(BuildContext context) {
    final suit = trumpSuit;
    final color = suit == null
        ? Colors.white70
        : (suit.isRed ? Colors.red.shade200 : Colors.white);

    final String sourceLabel;
    switch (trumpSource) {
      case TrumpSource.declared:
        sourceLabel = 'объявлен';
        break;
      case TrumpSource.dealerLastCard:
        sourceLabel = 'посл. карта';
        break;
      case null:
        sourceLabel = '—';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Козырь: ',
            style: TextStyle(color: Colors.white70, fontSize: 10),
          ),
          Text(
            suit == null ? '—' : suit.symbol,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            suit == null ? sourceLabel : '($sourceLabel)',
            style: const TextStyle(color: Colors.white70, fontSize: 9),
          ),
          if (flippedCard != null) ...[
            const SizedBox(width: 4),
            CardWidget(
              card: flippedCard!,
              faceUp: true,
              width: 18,
              height: 26,
            ),
          ],
        ],
      ),
    );
  }
}
