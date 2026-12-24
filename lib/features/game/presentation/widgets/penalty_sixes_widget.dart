import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/suit.dart';
import 'card_widget.dart';

/// Две мини-карты «шестёрок» для команды: число ярких значков = штраф (0..12).
class PenaltySixesWidget extends StatelessWidget {
  const PenaltySixesWidget({
    super.key,
    required this.penalty,
    required this.suit1,
    required this.suit2,
    this.cardWidth = 22,
    this.cardHeight = 32,
  });

  final int penalty;
  final Suit suit1;
  final Suit suit2;
  final double cardWidth;
  final double cardHeight;

  int get _clamped => penalty < 0 ? 0 : (penalty > 12 ? 12 : penalty);
  int get _card1Bright => _clamped > 6 ? 6 : _clamped;
  int get _card2Bright => _clamped > 6 ? _clamped - 6 : 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MiniSixCard(
          key: const ValueKey('penalty-sixes-card-0'),
          suit: suit1,
          brightCount: _card1Bright,
          width: cardWidth,
          height: cardHeight,
          highlightSixMarker: penalty >= 6,
        ),
        const SizedBox(width: 3),
        _MiniSixCard(
          key: const ValueKey('penalty-sixes-card-1'),
          suit: suit2,
          brightCount: _card2Bright,
          width: cardWidth,
          height: cardHeight,
        ),
      ],
    );
  }
}

/// Один значок масти на мини-карте: яркий или приглушённый.
class PenaltyPip extends StatelessWidget {
  const PenaltyPip({
    super.key,
    required this.suit,
    required this.bright,
  });

  final Suit suit;
  final bool bright;

  Color get color {
    final base = suit.isRed ? Colors.red.shade700 : Colors.black87;
    return bright ? base : base.withValues(alpha: 0.18);
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      suit.symbol,
      style: TextStyle(
        color: color,
        fontSize: 7,
        fontWeight: FontWeight.bold,
        height: 1,
      ),
    );
  }
}

class _MiniSixCard extends StatelessWidget {
  const _MiniSixCard({
    super.key,
    required this.suit,
    required this.brightCount,
    required this.width,
    required this.height,
    this.highlightSixMarker = false,
  });

  final Suit suit;
  final int brightCount;
  final double width;
  final double height;
  final bool highlightSixMarker;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: highlightSixMarker ? Colors.amber.shade700 : Colors.black26,
          width: highlightSixMarker ? 1.6 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var row = 0; row < 3; row++)
            Expanded(
              child: Row(
                children: [
                  for (var col = 0; col < 2; col++)
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: PenaltyPip(
                            suit: suit,
                            bright: (row * 2 + col) < brightCount,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
