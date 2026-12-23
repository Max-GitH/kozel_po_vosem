enum Rank {
  seven,
  eight,
  nine,
  ten,
  jack,
  queen,
  king,
  ace;

  int get points {
    switch (this) {
      case Rank.ace:
        return 11;
      case Rank.ten:
        return 10;
      case Rank.king:
        return 4;
      case Rank.queen:
        return 3;
      case Rank.jack:
        return 2;
      case Rank.nine:
      case Rank.eight:
      case Rank.seven:
        return 0;
    }
  }

  int get suitStrength {
    switch (this) {
      case Rank.ace:
        return 6;
      case Rank.ten:
        return 5;
      case Rank.king:
        return 4;
      case Rank.queen:
        return 3;
      case Rank.nine:
        return 2;
      case Rank.eight:
        return 1;
      case Rank.seven:
        return 0;
      case Rank.jack:
        return 99;
    }
  }
}
