import 'card.dart';

class FirstThreeResult {
  FirstThreeResult({
    required List<List<Card>> hands,
    required this.dealerIndex,
    required List<Card> remainingDeck,
  })  : hands = List<List<Card>>.unmodifiable(
          hands.map((hand) => List<Card>.unmodifiable(hand)),
        ),
        remainingDeck = List<Card>.unmodifiable(remainingDeck);

  final List<List<Card>> hands;
  final int dealerIndex;
  final List<Card> remainingDeck;

  int get trumpChooserIndex => (dealerIndex + 1) % 4;
}
