import 'card.dart';
import 'suit.dart';
import 'trump_choice.dart';

class RoundState {
  const RoundState({
    required this.roundNumber,
    required this.dealerIndex,
    this.hands = const <List<Card>>[[], [], [], []],
    this.remainingDeck = const <Card>[],
    this.trumpSuit,
    this.trumpSource,
    this.flippedCard,
    this.praiseByTeam,
    this.currentTrickPlays = const <Card>[],
    this.leadSuit,
    this.teamPoints = const <int>[0, 0],
    this.trickCounts = const <int>[0, 0],
    this.currentPlayerIndex,
  });

  final int roundNumber;
  final int dealerIndex;
  final List<List<Card>> hands;
  final List<Card> remainingDeck;
  final Suit? trumpSuit;
  final TrumpSource? trumpSource;
  final Card? flippedCard;
  final int? praiseByTeam;
  final List<Card> currentTrickPlays;
  final Suit? leadSuit;
  final List<int> teamPoints;
  final List<int> trickCounts;
  final int? currentPlayerIndex;

  int get trumpChooserIndex => (dealerIndex + 1) % 4;

  RoundState copyWith({
    int? roundNumber,
    int? dealerIndex,
    List<List<Card>>? hands,
    List<Card>? remainingDeck,
    Suit? trumpSuit,
    TrumpSource? trumpSource,
    Card? flippedCard,
    int? praiseByTeam,
    List<Card>? currentTrickPlays,
    Suit? leadSuit,
    List<int>? teamPoints,
    List<int>? trickCounts,
    int? currentPlayerIndex,
  }) {
    return RoundState(
      roundNumber: roundNumber ?? this.roundNumber,
      dealerIndex: dealerIndex ?? this.dealerIndex,
      hands: hands ?? this.hands,
      remainingDeck: remainingDeck ?? this.remainingDeck,
      trumpSuit: trumpSuit ?? this.trumpSuit,
      trumpSource: trumpSource ?? this.trumpSource,
      flippedCard: flippedCard ?? this.flippedCard,
      praiseByTeam: praiseByTeam ?? this.praiseByTeam,
      currentTrickPlays: currentTrickPlays ?? this.currentTrickPlays,
      leadSuit: leadSuit ?? this.leadSuit,
      teamPoints: teamPoints ?? this.teamPoints,
      trickCounts: trickCounts ?? this.trickCounts,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
    );
  }
}
