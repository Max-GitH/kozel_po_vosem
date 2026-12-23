import 'rank.dart';
import 'suit.dart';

class Card {
  const Card({required this.suit, required this.rank});

  final Suit suit;
  final Rank rank;

  int get points => rank.points;

  bool get isJack => rank == Rank.jack;

  bool isTrump(Suit trumpSuit) => isJack || suit == trumpSuit;

  bool beats(Card other, Suit trumpSuit, Suit leadSuit) {
    final thisIsTrump = isTrump(trumpSuit);
    final otherIsTrump = other.isTrump(trumpSuit);

    if (thisIsTrump != otherIsTrump) {
      return thisIsTrump;
    }

    if (thisIsTrump && otherIsTrump) {
      if (isJack != other.isJack) {
        return isJack;
      }
      if (isJack && other.isJack) {
        return suit.jackPriority > other.suit.jackPriority;
      }
      return rank.suitStrength > other.rank.suitStrength;
    }

    final thisFollowsLead = suit == leadSuit;
    final otherFollowsLead = other.suit == leadSuit;

    if (thisFollowsLead != otherFollowsLead) {
      return thisFollowsLead;
    }
    if (thisFollowsLead && otherFollowsLead) {
      return rank.suitStrength > other.rank.suitStrength;
    }
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is Card && other.suit == suit && other.rank == rank;

  @override
  int get hashCode => Object.hash(suit, rank);

  @override
  String toString() => 'Card(${rank.name} of ${suit.name})';
}
