import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/domain/entities/suit.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/penalty_sixes_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

Future<void> _pumpStack(WidgetTester tester, int penalty) async {
  await tester.pumpWidget(_wrap(
    PenaltySixesWidget(
      penalty: penalty,
      suit1: Suit.clubs,
      suit2: Suit.hearts,
      stacked: true,
      cardWidth: 42,
      cardHeight: 58,
      stackOffset: 8,
      label: 'Мы',
    ),
  ));
}

int _brightOnTop(WidgetTester tester) {
  final top = find.byKey(const ValueKey('penalty-sixes-top'));
  final pips = tester
      .widgetList<PenaltyPip>(
        find.descendant(of: top, matching: find.byType(PenaltyPip)),
      )
      .toList();
  return pips.where((p) => p.bright).length;
}

int _brightOnBottom(WidgetTester tester) {
  final bottom = find.byKey(const ValueKey('penalty-sixes-bottom'));
  if (bottom.evaluate().isEmpty) return 0;
  final pips = tester
      .widgetList<PenaltyPip>(
        find.descendant(of: bottom, matching: find.byType(PenaltyPip)),
      )
      .toList();
  return pips.where((p) => p.bright).length;
}

/// Яркие значки нижней карты, реально не перекрытые передней картой.
int _visibleBrightOnBottom(WidgetTester tester) {
  final bottom = find.byKey(const ValueKey('penalty-sixes-bottom'));
  if (bottom.evaluate().isEmpty) return 0;
  final topRect = tester.getRect(find.byKey(const ValueKey('penalty-sixes-top')));
  final pips = find.descendant(of: bottom, matching: find.byType(PenaltyPip));
  var visible = 0;
  for (final e in pips.evaluate()) {
    final pip = e.widget as PenaltyPip;
    if (!pip.bright) continue;
    final rect = tester.getRect(find.byWidget(pip));
    if (rect.bottom <= topRect.top + 0.01) visible++;
  }
  return visible;
}

void main() {
  group('PenaltySixesWidget stacked', () {
    testWidgets('P=0: только передняя рубашкой вверх, нижней не видно',
        (tester) async {
      await _pumpStack(tester, 0);

      expect(find.byKey(const ValueKey('penalty-sixes-top')), findsOneWidget);
      expect(find.byKey(const ValueKey('penalty-sixes-bottom')), findsNothing);
      expect(find.byType(PenaltyPip), findsNothing);
    });

    testWidgets('P=3: передняя рубашкой вверх, нижняя видна с 3 значками',
        (tester) async {
      await _pumpStack(tester, 3);

      expect(find.byKey(const ValueKey('penalty-sixes-top')), findsOneWidget);
      expect(find.byKey(const ValueKey('penalty-sixes-bottom')), findsOneWidget);
      expect(_brightOnTop(tester), 0);
      expect(_brightOnBottom(tester), 3);
    });

    testWidgets('P=6: передняя лицом (6 значков), нижняя скрыта',
        (tester) async {
      await _pumpStack(tester, 6);

      expect(find.byKey(const ValueKey('penalty-sixes-top')), findsOneWidget);
      expect(find.byKey(const ValueKey('penalty-sixes-bottom')), findsNothing);
      expect(_brightOnTop(tester), 6);
    });

    testWidgets('P=9: передняя лицом (6), нижняя с 3 значками',
        (tester) async {
      await _pumpStack(tester, 9);

      expect(find.byKey(const ValueKey('penalty-sixes-bottom')), findsOneWidget);
      expect(_brightOnTop(tester), 6);
      expect(_brightOnBottom(tester), 3);
    });

    testWidgets('P=12: передняя 6, нижняя 6', (tester) async {
      await _pumpStack(tester, 12);

      expect(_brightOnTop(tester), 6);
      expect(_brightOnBottom(tester), 6);
    });

    testWidgets('P=14: клэмп до 12 (6 + 6)', (tester) async {
      await _pumpStack(tester, 14);

      expect(_brightOnTop(tester), 6);
      expect(_brightOnBottom(tester), 6);
    });
  });

  testWidgets('P=3: видимых ярких значков ровно 3 (не перекрыты передней)', (tester) async {
    await _pumpStack(tester, 3);
    expect(_visibleBrightOnBottom(tester), 3);
    final w = tester.widget<PenaltySixesWidget>(find.byType(PenaltySixesWidget));
    expect(w.visibleBrightPips, 3);
  });

  testWidgets('P=9: передняя 6 видна, нижняя показывает 3 видимых', (tester) async {
    await _pumpStack(tester, 9);
    expect(_visibleBrightOnBottom(tester), 3);
    expect(_brightOnTop(tester), 6);
    final w = tester.widget<PenaltySixesWidget>(find.byType(PenaltySixesWidget));
    expect(w.visibleBrightPips, 9);
  });

  testWidgets('P=12: 12 видимых', (tester) async {
    await _pumpStack(tester, 12);
    final w = tester.widget<PenaltySixesWidget>(find.byType(PenaltySixesWidget));
    expect(w.visibleBrightPips, 12);
  });
}
