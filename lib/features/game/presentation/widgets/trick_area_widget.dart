import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import 'card_widget.dart';

/// Подпись автора карты взятки для тап-бейджа.
String trickAuthorLabel(int seat) {
  switch (seat) {
    case 0:
      return 'Вы';
    case 2:
      return 'Партнёр (место 2)';
    case 1:
      return 'Соперник (место 1)';
    case 3:
      return 'Соперник (место 3)';
    default:
      return '';
  }
}

/// Зона текущей взятки: 4 позиции вокруг центра.
class TrickAreaWidget extends StatefulWidget {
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

  @override
  State<TrickAreaWidget> createState() => _TrickAreaWidgetState();
}

class _TrickAreaWidgetState extends State<TrickAreaWidget> {
  static const Map<int, Alignment> _alignments = <int, Alignment>{
    0: Alignment.bottomCenter, // игрок
    1: Alignment.centerLeft, // левый соперник
    2: Alignment.topCenter, // партнёр
    3: Alignment.centerRight, // правый соперник
  };

  int? _badgeSeat;
  Timer? _badgeTimer;

  void _onCardTap(int seat) {
    _badgeTimer?.cancel();
    if (_badgeSeat == seat) {
      setState(() => _badgeSeat = null);
      return;
    }
    setState(() => _badgeSeat = seat);
    _badgeTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() => _badgeSeat = null);
    });
  }

  @override
  void dispose() {
    _badgeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bySeat = <int, Card>{
      for (final p in widget.plays) p.seat: p.card,
    };

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: widget.size * 0.55,
            height: widget.size * 0.55,
            decoration: BoxDecoration(
              color: Colors.green.shade700.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black12),
            ),
          ),
          if (widget.plays.isEmpty)
            const Text(
              'Взятка пуста',
              style: TextStyle(color: Colors.black45, fontSize: 12),
            ),
          for (final entry in _alignments.entries)
            if (bySeat[entry.key] != null)
              Align(
                alignment: entry.value,
                child: _TrickSlot(
                  slotKey: ValueKey('trick-slot-${entry.key}'),
                  seat: entry.key,
                  card: bySeat[entry.key]!,
                  isWinner: widget.winnerSeat == entry.key,
                  showAuthor: _badgeSeat == entry.key,
                  onTap: () => _onCardTap(entry.key),
                  cardWidth: widget.cardWidth,
                  cardHeight: widget.cardHeight,
                ),
              ),
        ],
      ),
    );
  }
}

class _TrickSlot extends StatelessWidget {
  const _TrickSlot({
    required this.slotKey,
    required this.seat,
    required this.card,
    required this.isWinner,
    required this.showAuthor,
    required this.onTap,
    required this.cardWidth,
    required this.cardHeight,
  });

  final Key slotKey;
  final int seat;
  final Card card;
  final bool isWinner;
  final bool showAuthor;
  final VoidCallback onTap;
  final double cardWidth;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: slotKey,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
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
            child: CardWidget(
              card: card,
              faceUp: true,
              width: cardWidth,
              height: cardHeight,
            ),
          ),
          if (showAuthor)
            Positioned(
              top: -16,
              left: -48,
              right: -48,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    trickAuthorLabel(seat),
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
