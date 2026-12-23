import 'rank.dart';
import 'suit.dart';

class Card {
  const Card({required this.suit, required this.rank});

  final Suit suit;
  final Rank rank;

  @override
  bool operator ==(Object other) =>
      other is Card && other.suit == suit && other.rank == rank;

  @override
  int get hashCode => Object.hash(suit, rank);

  @override
  String toString() => 'Card(${rank.name} of ${suit.name})';
}
