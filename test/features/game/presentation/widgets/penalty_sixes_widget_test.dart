import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/penalty_sixes_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

List<PenaltyPip> _pipsOf(WidgetTester tester, Suit suit) {
  return tester
      .widgetList<PenaltyPip>(find.byType(PenaltyPip))
      .where((p) => p.suit == suit)
      .toList();
}

int _brightOf(WidgetTester tester, Suit suit) {
  return _pipsOf(tester, suit).where((p) => p.bright).length;
}

Future<void> _pumpPenalty(
  WidgetTester tester,
  int penalty, {
  Suit suit1 = Suit.clubs,
  Suit suit2 = Suit.hearts,
}) async {
  await tester.pumpWidget(_wrap(
    PenaltySixesWidget(penalty: penalty, suit1: suit1, suit2: suit2),
  ));
}

void main() {
  group('PenaltySixesWidget', () {
    testWidgets('penalty 0: все значки приглушены', (tester) async {
      await _pumpPenalty(tester, 0);

      expect(_pipsOf(tester, Suit.clubs), hasLength(6));
      expect(_pipsOf(tester, Suit.hearts), hasLength(6));
      expect(_brightOf(tester, Suit.clubs), 0);
      expect(_brightOf(tester, Suit.hearts), 0);
    });

    testWidgets('penalty 3: 3 ярких на карте 1, 0 на карте 2',
        (tester) async {
      await _pumpPenalty(tester, 3);

      expect(_brightOf(tester, Suit.clubs), 3);
      expect(_brightOf(tester, Suit.hearts), 0);
    });

    testWidgets('penalty 6: 6 ярких на карте 1, 0 на карте 2',
        (tester) async {
      await _pumpPenalty(tester, 6);

      expect(_brightOf(tester, Suit.clubs), 6);
      expect(_brightOf(tester, Suit.hearts), 0);
    });

    testWidgets('penalty 9: 6 ярких на карте 1, 3 на карте 2',
        (tester) async {
      await _pumpPenalty(tester, 9);

      expect(_brightOf(tester, Suit.clubs), 6);
      expect(_brightOf(tester, Suit.hearts), 3);
    });

    testWidgets('penalty 12: по 6 ярких на обеих картах', (tester) async {
      await _pumpPenalty(tester, 12);

      expect(_brightOf(tester, Suit.clubs), 6);
      expect(_brightOf(tester, Suit.hearts), 6);
    });

    testWidgets('penalty > 12 (14): значки клэмпятся до 12',
        (tester) async {
      await _pumpPenalty(tester, 14);

      expect(_brightOf(tester, Suit.clubs), 6);
      expect(_brightOf(tester, Suit.hearts), 6);
    });

    test('цвет значка по масти: ♥♦ красные, ♣♠ чёрные', () {
      expect(
        const PenaltyPip(suit: Suit.hearts, bright: true).color,
        Colors.red.shade700,
      );
      expect(
        const PenaltyPip(suit: Suit.diamonds, bright: true).color,
        Colors.red.shade700,
      );
      expect(
        const PenaltyPip(suit: Suit.clubs, bright: true).color,
        Colors.black87,
      );
      expect(
        const PenaltyPip(suit: Suit.spades, bright: true).color,
        Colors.black87,
      );
      expect(
        const PenaltyPip(suit: Suit.hearts, bright: false).color,
        Colors.red.shade700.withValues(alpha: 0.18),
      );
    });
  });
}
