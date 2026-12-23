enum Suit {
  clubs,
  spades,
  hearts,
  diamonds;

  int get jackPriority {
    switch (this) {
      case Suit.clubs:
        return 4;
      case Suit.spades:
        return 3;
      case Suit.hearts:
        return 2;
      case Suit.diamonds:
        return 1;
    }
  }
}
