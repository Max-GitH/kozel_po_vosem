import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/round_points_pile_widget.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: Center(child: child))),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('RoundPointsPileWidget: отображает 0', (tester) async {
    await _pump(tester, const RoundPointsPileWidget(points: 0, label: 'Мы'));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Мы'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RoundPointsPileWidget),
        matching: find.byType(Stack),
      ),
      findsOneWidget,
    );
  });

  testWidgets('RoundPointsPileWidget: отображает 11', (tester) async {
    await _pump(tester, const RoundPointsPileWidget(points: 11, label: 'Мы'));
    expect(find.text('11'), findsOneWidget);
  });

  testWidgets('RoundPointsPileWidget: отображает 60', (tester) async {
    await _pump(tester, const RoundPointsPileWidget(points: 60, label: 'Они'));
    expect(find.text('60'), findsOneWidget);
    expect(find.text('Они'), findsOneWidget);
  });

  testWidgets('RoundPointsPileWidget: отображает 120', (tester) async {
    await _pump(tester, const RoundPointsPileWidget(points: 120, label: 'Они'));
    expect(find.text('120'), findsOneWidget);
  });

  testWidgets('RoundPointsPileWidget: кучка карт присутствует (4 рубашки)',
      (tester) async {
    await _pump(tester, const RoundPointsPileWidget(points: 5, label: 'Мы'));
    final stack = tester.widget<Stack>(find.byType(Stack).first);
    expect(stack.children.length, 4);
  });

  testWidgets('RoundPointsPileWidget: 0 не скрывается', (tester) async {
    await _pump(tester, const RoundPointsPileWidget(points: 0, label: 'Они'));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Они'), findsOneWidget);
  });
}
