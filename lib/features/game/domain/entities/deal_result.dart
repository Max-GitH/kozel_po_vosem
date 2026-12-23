import 'card.dart';

class DealResult {
  DealResult({
    required List<List<Card>> hands,
    required this.trumpChooserIndex,
    required List<Card> remaining,
  })  : hands = List<List<Card>>.unmodifiable(
          hands.map((hand) => List<Card>.unmodifiable(hand)),
        ),
        remaining = List<Card>.unmodifiable(remaining);

  final List<List<Card>> hands;
  final int trumpChooserIndex;
  final List<Card> remaining;
}
