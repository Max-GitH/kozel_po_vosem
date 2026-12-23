import '../entities/card.dart';
import '../entities/deal_result.dart';
import '../entities/first_three_result.dart';
import '../entities/trump_choice.dart';

FirstThreeResult dealFirstThree(List<Card> deck, int dealerIndex) {
  if (deck.length != 32) {
    throw ArgumentError.value(
      deck.length,
      'deck.length',
      'Deck must contain exactly 32 cards',
    );
  }
  if (dealerIndex < 0 || dealerIndex > 3) {
    throw RangeError.range(dealerIndex, 0, 3, 'dealerIndex');
  }
  if (deck.toSet().length != deck.length) {
    throw ArgumentError('Deck contains duplicate cards');
  }

  final hands = List.generate(4, (_) => <Card>[]);
  final startIndex = (dealerIndex + 1) % 4;
  var deckIndex = 0;

  for (var round = 0; round < 3; round++) {
    for (var offset = 0; offset < 4; offset++) {
      final playerIndex = (startIndex + offset) % 4;
      hands[playerIndex].add(deck[deckIndex++]);
    }
  }

  return FirstThreeResult(
    hands: hands,
    dealerIndex: dealerIndex,
    remainingDeck: deck.sublist(deckIndex),
  );
}

DealResult completeDeal(
  FirstThreeResult firstThree,
  TrumpChoice trumpChoice,
) {
  if (firstThree.hands.length != 4 ||
      firstThree.hands.any((hand) => hand.length != 3)) {
    throw ArgumentError('FirstThreeResult must contain 4 hands of 3 cards');
  }
  if (firstThree.remainingDeck.length != 20) {
    throw ArgumentError.value(
      firstThree.remainingDeck.length,
      'remainingDeck.length',
      'Remaining deck must contain exactly 20 cards',
    );
  }

  final allCards = <Card>[
    ...firstThree.hands.expand((hand) => hand),
    ...firstThree.remainingDeck,
  ];
  if (allCards.toSet().length != allCards.length) {
    throw ArgumentError('Cards contain duplicates');
  }

  final hands = [
    for (final hand in firstThree.hands) List<Card>.from(hand),
  ];
  final startIndex = (firstThree.dealerIndex + 1) % 4;
  final remaining = firstThree.remainingDeck;
  var deckIndex = 0;

  void dealRounds(int rounds) {
    for (var r = 0; r < rounds; r++) {
      for (var offset = 0; offset < 4; offset++) {
        final playerIndex = (startIndex + offset) % 4;
        hands[playerIndex].add(remaining[deckIndex++]);
      }
    }
  }

  dealRounds(2);
  dealRounds(3);

  final lastCard = remaining[remaining.length - 1];

  switch (trumpChoice) {
    case Declared(:final suit):
      return DealResult(
        hands: hands,
        dealerIndex: firstThree.dealerIndex,
        trumpChooserIndex: firstThree.trumpChooserIndex,
        trumpSuit: suit,
        trumpSource: TrumpSource.declared,
        flippedCard: null,
        praiseByTeam: firstThree.trumpChooserIndex % 2,
      );
    case Refused():
      return DealResult(
        hands: hands,
        dealerIndex: firstThree.dealerIndex,
        trumpChooserIndex: firstThree.trumpChooserIndex,
        trumpSuit: lastCard.suit,
        trumpSource: TrumpSource.dealerLastCard,
        flippedCard: lastCard,
        praiseByTeam: firstThree.trumpChooserIndex % 2,
      );
  }
}

int rotateDealer(int dealerIndex) {
  if (dealerIndex < 0 || dealerIndex > 3) {
    throw RangeError.range(dealerIndex, 0, 3, 'dealerIndex');
  }
  return (dealerIndex + 1) % 4;
}
