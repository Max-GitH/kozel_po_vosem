import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/card_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('CardWidget', () {
    testWidgets('faceUp показывает русский ранг и масть', (tester) async {
      await tester.pumpWidget(_wrap(
        const CardWidget(card: Card(suit: Suit.hearts, rank: Rank.ace)),
      ));

      expect(find.text('Т'), findsOneWidget);
      expect(find.text('♥'), findsNWidgets(2));
      expect(find.text('КОЗ'), findsNothing);
    });

    testWidgets('валет помечается КОЗ', (tester) async {
      await tester.pumpWidget(_wrap(
        const CardWidget(card: Card(suit: Suit.clubs, rank: Rank.jack)),
      ));

      expect(find.text('В'), findsOneWidget);
      expect(find.text('КОЗ'), findsOneWidget);
    });

    testWidgets('faceDown не показывает ранг и масть', (tester) async {
      await tester.pumpWidget(_wrap(
        const CardWidget(
          card: Card(suit: Suit.clubs, rank: Rank.seven),
          faceUp: false,
        ),
      ));

      expect(find.text('7'), findsNothing);
      expect(find.text('♣'), findsNothing);
      expect(find.text('КОЗ'), findsNothing);
    });

    testWidgets('isValid=false приглушает карту (Opacity 0.35)',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const CardWidget(
          card: Card(suit: Suit.spades, rank: Rank.ten),
          isValid: false,
        ),
      ));

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 0.35);
    });

    testWidgets('onTap срабатывает для faceUp и не срабатывает для рубашки',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(_wrap(
        CardWidget(
          card: const Card(suit: Suit.diamonds, rank: Rank.king),
          onTap: () => taps++,
        ),
      ));
      await tester.tap(find.byType(CardWidget));
      expect(taps, 1);

      await tester.pumpWidget(_wrap(
        CardWidget(
          card: const Card(suit: Suit.diamonds, rank: Rank.king),
          faceUp: false,
          onTap: () => taps++,
        ),
      ));
      await tester.tap(find.byType(CardWidget));
      expect(taps, 1);
    });
  });
}
