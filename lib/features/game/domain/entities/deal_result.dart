import 'card.dart';
import 'suit.dart';
import 'trump_choice.dart';

class DealResult {
  DealResult({
    required List<List<Card>> hands,
    required this.dealerIndex,
    required this.trumpChooserIndex,
    required this.trumpSuit,
    required this.trumpSource,
    required this.flippedCard,
    required this.praiseByTeam,
  }) : hands = List<List<Card>>.unmodifiable(
          hands.map((hand) => List<Card>.unmodifiable(hand)),
        );

  final List<List<Card>> hands;
  final int dealerIndex;
  final int trumpChooserIndex;
  final Suit trumpSuit;
  final TrumpSource trumpSource;
  final Card? flippedCard;
  final int praiseByTeam;
}
