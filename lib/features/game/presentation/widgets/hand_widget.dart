import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import 'card_widget.dart';

/// Рука игрока (seat 0): горизонтальный скролл, подсветка валидных карт.
class HandWidget extends StatelessWidget {
  const HandWidget({
    super.key,
    required this.cards,
    required this.isPlayable,
    required this.onCardTap,
    this.enabled = true,
    this.selectedCard,
    this.sort = true,
    this.cardWidth = 68,
    this.cardHeight = 102,
    this.spacing = 6,
  });

  final List<Card> cards;
  final bool Function(Card card) isPlayable;
  final void Function(Card card) onCardTap;
  final bool enabled;
  final Card? selectedCard;
  final bool sort;
  final double cardWidth;
  final double cardHeight;
  final double spacing;

  List<Card> _sorted(List<Card> input) {
    if (!sort) return input;
    final list = List<Card>.from(input);
    list.sort((a, b) {
      final suitCmp = a.suit.index.compareTo(b.suit.index);
      if (suitCmp != 0) return suitCmp;
      return b.rank.suitStrength.compareTo(a.rank.suitStrength);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final ordered = _sorted(cards);

    if (ordered.isEmpty) {
      return const SizedBox(
        height: 102,
        child: Center(
          child: Text(
            'Карт нет',
            style: TextStyle(color: Colors.black45),
          ),
        ),
      );
    }

    return SizedBox(
      height: cardHeight + 12,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < ordered.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              Builder(
                builder: (context) {
                  final card = ordered[i];
                  final valid = isPlayable(card);
                  final selected = selectedCard == card;
                  return CardWidget(
                    card: card,
                    faceUp: true,
                    isValid: valid || !enabled,
                    selected: selected,
                    width: cardWidth,
                    height: cardHeight,
                    onTap: enabled && valid ? () => onCardTap(card) : null,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
