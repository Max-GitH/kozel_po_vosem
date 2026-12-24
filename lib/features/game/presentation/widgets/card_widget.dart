import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import '../../domain/entities/rank.dart';
import '../../domain/entities/suit.dart';

/// Цвет масти для UI.
extension SuitUiColor on Suit {
  bool get isRed => this == Suit.hearts || this == Suit.diamonds;
}

/// Символ масти для UI.
extension SuitUiSymbol on Suit {
  String get symbol {
    switch (this) {
      case Suit.clubs:
        return '♣';
      case Suit.spades:
        return '♠';
      case Suit.hearts:
        return '♥';
      case Suit.diamonds:
        return '♦';
    }
  }
}

/// Русская подпись ранга.
extension RankUiLabel on Rank {
  String get label {
    switch (this) {
      case Rank.seven:
        return '7';
      case Rank.eight:
        return '8';
      case Rank.nine:
        return '9';
      case Rank.ten:
        return '10';
      case Rank.jack:
        return 'В';
      case Rank.queen:
        return 'Д';
      case Rank.king:
        return 'К';
      case Rank.ace:
        return 'Т';
    }
  }
}

class CardWidget extends StatelessWidget {
  const CardWidget({
    super.key,
    required this.card,
    this.faceUp = true,
    this.onTap,
    this.isValid = true,
    this.selected = false,
    this.width = 64,
    this.height = 96,
  });

  final Card card;
  final bool faceUp;
  final VoidCallback? onTap;
  final bool isValid;
  final bool selected;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final canTap = faceUp && onTap != null;

    return Opacity(
      opacity: isValid ? 1.0 : 0.35,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canTap ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: faceUp ? Colors.white : Colors.blueGrey.shade700,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? Colors.amber
                  : (faceUp ? Colors.black26 : Colors.black54),
              width: selected ? 3 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: faceUp
              ? _CardFace(
                  card: card,
                  color: card.suit.isRed
                      ? Colors.red.shade700
                      : Colors.black87,
                )
              : const _CardBack(),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.card, required this.color});

  final Card card;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 4,
          left: 4,
          child: Text(
            card.rank.label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: Text(
            card.suit.symbol,
            style: TextStyle(
              color: color,
              fontSize: 13,
              height: 1,
            ),
          ),
        ),
        Center(
          child: Text(
            card.suit.symbol,
            style: TextStyle(
              color: color,
              fontSize: 28,
              height: 1,
            ),
          ),
        ),
        if (card.isJack)
          Positioned(
            bottom: 2,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'КОЗ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 28,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white54),
        ),
      ),
    );
  }
}
