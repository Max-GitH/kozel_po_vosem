import 'card.dart';
import 'player.dart';

class Trick {
  const Trick({required this.leaderId, this.plays = const {}});

  final String leaderId;
  final Map<Player, Card> plays;
}
