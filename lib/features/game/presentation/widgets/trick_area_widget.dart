import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import 'card_widget.dart';

/// Зона текущей взятки: 4 позиции вокруг центра.
class TrickAreaWidget extends StatelessWidget {
  const TrickAreaWidget({
    super.key,
    required this.plays,
    this.winnerSeat,
    this.cardWidth = 52,
    this.cardHeight = 78,
    this.size = 200,
  });

  /// Карты взятки: seat -> card. Порядок не важен.
  final List<({int seat, Card card})> plays;

  /// Сид победителя взятки (подсветка после resolve).
  final int? winnerSeat;

  final double cardWidth;
  final double cardHeight;
  final double size;

  static const Map<int, Alignment> _alignments = <int, Alignment>{
    0: Alignment.bottomCenter, // игрок
    1: Alignment.centerLeft, // левый соперник
    2: Alignment.topCenter, // партнёр
    3: Alignment.centerRight, // правый соперник
  };

  @override
  Widget build(BuildContext context) {
    final bySeat = <int, Card>{
      for (final p in plays) p.seat: p.card,
    };

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.55,
            height: size * 0.55,
            decoration: BoxDecoration(
              color: Colors.green.shade700.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black12),
            ),
          ),
          if (plays.isEmpty)
            const Text(
              'Взятка пуста',
              style: TextStyle(color: Colors.black45, fontSize: 12),
            ),
          for (final entry in _alignments.entries)
            if (bySeat[entry.key] != null)
              Align(
                alignment: entry.value,
                child: _TrickSlot(
                  seat: entry.key,
                  card: bySeat[entry.key]!,
                  isWinner: winnerSeat == entry.key,
                  cardWidth: cardWidth,
                  cardHeight: cardHeight,
                ),
              ),
        ],
      ),
    );
  }
}

class _TrickSlot extends StatelessWidget {
  const _TrickSlot({
    required this.seat,
    required this.card,
    required this.isWinner,
    required this.cardWidth,
    required this.cardHeight,
  });

  final int seat;
  final Card card;
  final bool isWinner;
  final double cardWidth;
  final double cardHeight;

  String get _seatLabel {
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
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: isWinner
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withValues(alpha: 0.6),
                  blurRadius: 10,
                ),
              ],
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _seatLabel,
            style: TextStyle(
              fontSize: 9,
              fontWeight: isWinner ? FontWeight.bold : FontWeight.normal,
              color: isWinner ? Colors.amber.shade800 : Colors.black54,
            ),
          ),
          const SizedBox(height: 2),
          CardWidget(
            card: card,
            faceUp: true,
            width: cardWidth,
            height: cardHeight,
          ),
        ],
      ),
    );
  }
}
