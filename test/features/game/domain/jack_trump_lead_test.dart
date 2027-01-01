import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/game_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/round_state.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/usecases/play_card.dart';

void main() {
  test('lead by jack sets leadSuit = trumpSuit', () {
    const jackDiamonds = Card(suit: Suit.diamonds, rank: Rank.jack);
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        hands: <List<Card>>[
          <Card>[Card(suit: Suit.spades, rank: Rank.seven)],
          <Card>[Card(suit: Suit.diamonds, rank: Rank.jack)],
          <Card>[Card(suit: Suit.hearts, rank: Rank.seven)],
          <Card>[Card(suit: Suit.clubs, rank: Rank.seven)],
        ],
        trumpSuit: Suit.spades,
        currentPlayerIndex: 1,
      ),
      dealerIndex: 0,
    );

    final after = const PlayCard()(state, 1, jackDiamonds);
    expect(after.roundState.leadSuit, Suit.spades);
  });

  test('lead by trump card (non-jack) sets leadSuit = trumpSuit', () {
    const trumpSeven = Card(suit: Suit.spades, rank: Rank.seven);
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        hands: <List<Card>>[
          <Card>[Card(suit: Suit.hearts, rank: Rank.seven)],
          <Card>[Card(suit: Suit.spades, rank: Rank.seven)],
          <Card>[Card(suit: Suit.hearts, rank: Rank.eight)],
          <Card>[Card(suit: Suit.clubs, rank: Rank.seven)],
        ],
        trumpSuit: Suit.spades,
        currentPlayerIndex: 1,
      ),
      dealerIndex: 0,
    );

    final after = const PlayCard()(state, 1, trumpSeven);
    expect(after.roundState.leadSuit, Suit.spades);
  });

  test('lead by non-trump card sets leadSuit = its suit', () {
    const heartSeven = Card(suit: Suit.hearts, rank: Rank.seven);
    const state = GameState(
      roundState: RoundState(
        roundNumber: 1,
        dealerIndex: 0,
        hands: <List<Card>>[
          <Card>[Card(suit: Suit.spades, rank: Rank.seven)],
          <Card>[Card(suit: Suit.hearts, rank: Rank.seven)],
          <Card>[Card(suit: Suit.hearts, rank: Rank.eight)],
          <Card>[Card(suit: Suit.clubs, rank: Rank.seven)],
        ],
        trumpSuit: Suit.spades,
        currentPlayerIndex: 1,
      ),
      dealerIndex: 0,
    );

    final after = const PlayCard()(state, 1, heartSeven);
    expect(after.roundState.leadSuit, Suit.hearts);
  });
}
