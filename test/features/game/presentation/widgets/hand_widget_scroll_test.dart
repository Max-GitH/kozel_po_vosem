import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/hand_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

List<Card> _manyCards(int count) {
  final result = <Card>[];
  for (var i = 0; i < count; i++) {
    final suit = Suit.values[i % 4];
    final rank = Rank.values[(i ~/ 4) % 8];
    result.add(Card(suit: suit, rank: rank));
  }
  return result;
}

double _scrollOffset(WidgetTester tester) {
  final sv = tester.widget<SingleChildScrollView>(
    find.byType(SingleChildScrollView),
  );
  return sv.controller!.offset;
}

Widget _host({
  required List<Card> cards,
  required bool Function(Card) isPlayable,
  required bool enabled,
  double width = 300,
  void Function(Card)? onTap,
}) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: width,
        child: HandWidget(
          cards: cards,
          isPlayable: isPlayable,
          enabled: enabled,
          onCardTap: onTap ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('HandWidget: автоскролл к валидной карте за правым краем',
      (tester) async {
    final cards = _manyCards(10);
    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: (c) => c.suit == Suit.diamonds,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), greaterThan(0));
    expect(
      find.byKey(const ValueKey('hand-valid-indicator-left')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('hand-valid-indicator-right')),
      findsNothing,
    );
  });

  testWidgets('HandWidget: первая валидная видна — скролл не меняется',
      (tester) async {
    final cards = _manyCards(10);
    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: (c) => c.suit == Suit.clubs,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), 0);
  });

  testWidgets('HandWidget: все карты валидны — остаёмся в начале',
      (tester) async {
    final cards = _manyCards(10);
    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: (c) => true,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), 0);
  });

  testWidgets('HandWidget: индикатор скрытых валидных появляется',
      (tester) async {
    final cards = _manyCards(12);
    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: (c) => c.suit == Suit.hearts || c.suit == Suit.diamonds,
      enabled: true,
      width: 250,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), greaterThan(0));
    expect(
      find.byKey(const ValueKey('hand-valid-indicator-right')),
      findsOneWidget,
    );
  });

  testWidgets('HandWidget: сброс скролла при новой руке', (tester) async {
    final cards = _manyCards(10);
    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: (c) => c.suit == Suit.diamonds,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), greaterThan(0));

    await tester.pumpWidget(_host(
      cards: _manyCards(3),
      isPlayable: (c) => true,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), 0);
  });

  testWidgets('HandWidget: повторный rebuild не возвращает скролл',
      (tester) async {
    final cards = _manyCards(10);
    bool isPlayable(Card c) => c.suit == Suit.diamonds;
    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: isPlayable,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    final before = _scrollOffset(tester);
    expect(before, greaterThan(0));

    await tester.pumpWidget(_host(
      cards: cards,
      isPlayable: isPlayable,
      enabled: true,
    ));
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), before);
  });
}
