import 'suit.dart';

sealed class TrumpChoice {
  const TrumpChoice();
}

final class Declared extends TrumpChoice {
  const Declared(this.suit);

  final Suit suit;
}

final class Refused extends TrumpChoice {
  const Refused();
}

enum TrumpSource { declared, dealerLastCard }
