import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/trump_choice.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/praise_dialog.dart';
import 'package:material_ui/material_ui.dart' hide Card;

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: child),
    );

void main() {
  group('PraiseDialog', () {
    testWidgets('показывает 4 масти и кнопку Отказаться', (tester) async {
      await tester.pumpWidget(_wrap(
        PraiseDialog(onChoice: (_) {}),
      ));

      expect(find.text('♣'), findsOneWidget);
      expect(find.text('♠'), findsOneWidget);
      expect(find.text('♥'), findsOneWidget);
      expect(find.text('♦'), findsOneWidget);
      expect(find.text('Отказаться'), findsOneWidget);
    });

    testWidgets('нажатие на масть возвращает Declared(suit)', (tester) async {
      final choices = <TrumpChoice>[];
      await tester.pumpWidget(_wrap(
        PraiseDialog(onChoice: choices.add),
      ));

      await tester.tap(find.text('♥'));
      await tester.pumpAndSettle();

      expect(choices, hasLength(1));
      expect(choices.single, isA<Declared>());
      expect((choices.single as Declared).suit, Suit.hearts);
    });

    testWidgets('нажатие Отказаться возвращает Refused', (tester) async {
      final choices = <TrumpChoice>[];
      await tester.pumpWidget(_wrap(
        PraiseDialog(onChoice: choices.add),
      ));

      await tester.tap(find.text('Отказаться'));
      await tester.pumpAndSettle();

      expect(choices, hasLength(1));
      expect(choices.single, isA<Refused>());
    });
  });
}
