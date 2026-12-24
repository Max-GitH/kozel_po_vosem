import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import '../../domain/entities/rank.dart';
import '../../domain/entities/suit.dart';
import 'card_widget.dart';

/// Рука оппонента/партнёра: рубашки карт + счётчик.
class OpponentHandWidget extends StatelessWidget {
  const OpponentHandWidget({
    super.key,
    required this.cardCount,
    this.label,
    this.isTurn = false,
    this.isDealer = false,
    this.axis = Axis.horizontal,
    this.cardWidth = 36,
    this.cardHeight = 54,
  });

  final int cardCount;
  final String? label;
  final bool isTurn;
  final bool isDealer;
  final Axis axis;
  final double cardWidth;
  final double cardHeight;

  static const Card _dummyCard = Card(suit: Suit.clubs, rank: Rank.seven);

  double get _step {
    if (axis == Axis.horizontal) {
      return cardWidth * 0.45;
    }
    return cardHeight * 0.30;
  }

  double get _stackWidth {
    if (cardCount == 0) return cardWidth;
    if (axis == Axis.horizontal) {
      return cardWidth + (cardCount - 1) * _step;
    }
    return cardWidth;
  }

  double get _stackHeight {
    if (cardCount == 0) return cardHeight;
    if (axis == Axis.horizontal) {
      return cardHeight;
    }
    return cardHeight + (cardCount - 1) * _step;
  }

  @override
  Widget build(BuildContext context) {
    final backs = SizedBox(
      width: _stackWidth,
      height: _stackHeight,
      child: Stack(
        children: [
          for (var i = 0; i < cardCount; i++)
            Positioned(
              left: axis == Axis.horizontal ? i * _step : 0,
              top: axis == Axis.horizontal ? 0 : i * _step,
              child: CardWidget(
                card: _dummyCard,
                faceUp: false,
                width: cardWidth,
                height: cardHeight,
              ),
            ),
        ],
      ),
    );

    final headerChildren = <Widget>[
      if (label != null)
        Text(
          label!,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isTurn ? FontWeight.bold : FontWeight.normal,
            color: isTurn ? Colors.amber.shade700 : Colors.black87,
          ),
        ),
      if (isDealer)
        Container(
          margin: const EdgeInsets.only(left: 4),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: Colors.brown.shade400,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'Д',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
        ),
      const SizedBox(width: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$cardCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            height: 1,
          ),
        ),
      ),
    ];

    final header = Row(
      mainAxisSize: MainAxisSize.min,
      children: headerChildren,
    );

    final content = axis == Axis.horizontal
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              header,
              const SizedBox(height: 4),
              backs,
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              backs,
              const SizedBox(width: 6),
              header,
            ],
          );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isTurn ? Colors.amber.withValues(alpha: 0.15) : null,
        borderRadius: BorderRadius.circular(8),
        border: isTurn
            ? Border.all(color: Colors.amber, width: 2)
            : null,
      ),
      child: content,
    );
  }
}
