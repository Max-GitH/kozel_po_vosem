import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/suit.dart';
import '../../domain/entities/trump_choice.dart';
import 'card_widget.dart';

/// Диалог выбора козыря («хвала»): 4 масти + «Отказаться».
class PraiseDialog extends StatelessWidget {
  const PraiseDialog({super.key, required this.onChoice});

  final ValueChanged<TrumpChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Хвала'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Выберите козырь или откажитесь — '
            'тогда козырем станет последняя карта раздающего.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final suit in Suit.values)
                _SuitButton(
                  suit: suit,
                  onTap: () => onChoice(Declared(suit)),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => onChoice(const Refused()),
          child: const Text('Отказаться'),
        ),
      ],
    );
  }
}

class _SuitButton extends StatelessWidget {
  const _SuitButton({required this.suit, required this.onTap});

  final Suit suit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = suit.isRed ? Colors.red.shade700 : Colors.black87;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          suit.symbol,
          style: TextStyle(
            color: color,
            fontSize: 30,
            fontWeight: FontWeight.bold,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Показывает [PraiseDialog] и возвращает выбранный [TrumpChoice].
Future<TrumpChoice?> showPraiseDialog(BuildContext context) {
  return showDialog<TrumpChoice>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PraiseDialog(
      onChoice: (choice) => Navigator.of(dialogContext).pop(choice),
    ),
  );
}
