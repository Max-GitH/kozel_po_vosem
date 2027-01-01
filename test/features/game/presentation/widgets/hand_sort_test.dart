import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/card_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/hand_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

Widget _host(List<Card> cards, Suit? trump) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 400,
        child: HandWidget(
          cards: cards,
          trumpSuit: trump,
          isPlayable: (c) => true,
          onCardTap: (_) {},
          enabled: false,
        ),
      ),
    ),
  );
}

List<Card> _order(WidgetTester tester) {
  final widgets = tester.widgetList<CardWidget>(find.byType(CardWidget));
  return [for (final w in widgets) w.card];
}

void main() {
  testWidgets('sort: trumps right, J clubs rightmost', (tester) async {
    const cards = [
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.clubs, rank: Rank.jack),
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.diamonds, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.ace),
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.jack),
    ];
    await tester.pumpWidget(_host(cards, Suit.spades));
    await tester.pumpAndSettle();
    final order = _order(tester);
    expect(order, const [
      Card(suit: Suit.diamonds, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.ace),
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.spades, rank: Rank.jack),
      Card(suit: Suit.clubs, rank: Rank.jack),
    ]);
  });

  testWidgets('sort: null trump -> suit order spades clubs diamonds hearts', (tester) async {
    const cards = [
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.clubs, rank: Rank.jack),
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.diamonds, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.ace),
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.jack),
    ];
    await tester.pumpWidget(_host(cards, null));
    await tester.pumpAndSettle();
    final order = _order(tester);
    expect(order, const [
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.spades, rank: Rank.ace),
      Card(suit: Suit.spades, rank: Rank.jack),
      Card(suit: Suit.clubs, rank: Rank.jack),
      Card(suit: Suit.diamonds, rank: Rank.seven),
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.hearts, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.ace),
    ]);
  });

  testWidgets('sort: all jacks in trump group', (tester) async {
    const cards = [
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.clubs, rank: Rank.jack),
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.diamonds, rank: Rank.jack),
    ];
    await tester.pumpWidget(_host(cards, Suit.hearts));
    await tester.pumpAndSettle();
    final order = _order(tester);
    expect(order, const [
      Card(suit: Suit.spades, rank: Rank.seven),
      Card(suit: Suit.hearts, rank: Rank.ace),
      Card(suit: Suit.diamonds, rank: Rank.jack),
      Card(suit: Suit.clubs, rank: Rank.jack),
    ]);
  });
}
