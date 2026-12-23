import '../entities/card.dart';
import '../entities/deal_result.dart';

DealResult deal(List<Card> deck, int firstPlayerIndex) {
  if (deck.length != 32) {
    throw ArgumentError.value(
      deck.length,
      'deck.length',
      'Deck must contain exactly 32 cards',
    );
  }
  if (firstPlayerIndex < 0 || firstPlayerIndex >= 4) {
    throw RangeError.range(firstPlayerIndex, 0, 3, 'firstPlayerIndex');
  }
  if (deck.toSet().length != deck.length) {
    throw ArgumentError('Deck contains duplicate cards');
  }

  final hands = List.generate(4, (_) => <Card>[]);
  var index = 0;

  void dealRound(int count) {
    for (var p = 0; p < 4; p++) {
      final playerIndex = (firstPlayerIndex + p) % 4;
      for (var c = 0; c < count; c++) {
        hands[playerIndex].add(deck[index++]);
      }
    }
  }

  dealRound(3);
  dealRound(2);
  dealRound(3);

  return DealResult(
    hands: hands,
    trumpChooserIndex: firstPlayerIndex,
    remaining: const <Card>[],
  );
}
