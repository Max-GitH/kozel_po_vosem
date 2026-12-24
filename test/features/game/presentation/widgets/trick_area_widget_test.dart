import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/card.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/rank.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/trick_area_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

const _card = Card(suit: Suit.hearts, rank: Rank.ace);

Future<void> _pumpSlot(WidgetTester tester, int seat) async {
  await tester.pumpWidget(_wrap(
    TrickAreaWidget(
      plays: [(seat: seat, card: _card)],
    ),
  ));
}

void main() {
  group('TrickAreaWidget', () {
    testWidgets('постоянных подписей Партнёр/Соперник нет', (tester) async {
      await tester.pumpWidget(_wrap(
        const TrickAreaWidget(
          plays: [
            (seat: 1, card: _card),
            (seat: 2, card: _card),
            (seat: 3, card: _card),
          ],
        ),
      ));

      expect(find.text('Партнёр'), findsNothing);
      expect(find.text('Соперник'), findsNothing);
      expect(find.text('Вы'), findsNothing);
    });

    testWidgets('тап по карте seat 0 показывает «Вы» и скрывает по тапу',
        (tester) async {
      await _pumpSlot(tester, 0);
      await tester.tap(find.byKey(const ValueKey('trick-slot-0')));
      await tester.pump();

      expect(find.text('Вы'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('trick-slot-0')));
      await tester.pump();

      expect(find.text('Вы'), findsNothing);
    });

    testWidgets('тап по карте seat 1 показывает «Соперник (место 1)»',
        (tester) async {
      await _pumpSlot(tester, 1);
      await tester.tap(find.byKey(const ValueKey('trick-slot-1')));
      await tester.pump();

      expect(find.text('Соперник (место 1)'), findsOneWidget);
    });

    testWidgets('тап по карте seat 2 показывает «Партнёр (место 2)»',
        (tester) async {
      await _pumpSlot(tester, 2);
      await tester.tap(find.byKey(const ValueKey('trick-slot-2')));
      await tester.pump();

      expect(find.text('Партнёр (место 2)'), findsOneWidget);
    });

    testWidgets('тап по карте seat 3 показывает «Соперник (место 3)»',
        (tester) async {
      await _pumpSlot(tester, 3);
      await tester.tap(find.byKey(const ValueKey('trick-slot-3')));
      await tester.pump();

      expect(find.text('Соперник (место 3)'), findsOneWidget);
    });

    testWidgets('бейдж исчезает через ~1.6 сек', (tester) async {
      await _pumpSlot(tester, 1);
      await tester.tap(find.byKey(const ValueKey('trick-slot-1')));
      await tester.pump();
      expect(find.text('Соперник (место 1)'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1700));
      await tester.pump();

      expect(find.text('Соперник (место 1)'), findsNothing);
    });

    testWidgets('тап по другой карте переключает бейдж', (tester) async {
      await tester.pumpWidget(_wrap(
        const TrickAreaWidget(
          plays: [
            (seat: 1, card: _card),
            (seat: 2, card: _card),
          ],
        ),
      ));

      await tester.tap(find.byKey(const ValueKey('trick-slot-1')));
      await tester.pump();
      expect(find.text('Соперник (место 1)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('trick-slot-2')));
      await tester.pump();
      expect(find.text('Соперник (место 1)'), findsNothing);
      expect(find.text('Партнёр (место 2)'), findsOneWidget);
    });
  });
}
