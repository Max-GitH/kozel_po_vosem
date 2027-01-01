import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/presentation/controllers/game_controller.dart';
import 'package:kozel_po_vosem/features/game/presentation/screens/game_screen.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/hand_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/opponent_hand_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/penalty_sixes_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/round_points_pile_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/score_bar_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/trick_area_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

void main() {
  testWidgets('GameScreen: стол, шапка без шестёрок, 2 стопки на поле',
      (tester) async {
    final controller = GameController(
      botDelay: Duration.zero,
      trickPause: Duration.zero,
      roundPause: Duration.zero,
      random: Random(1),
      suitRandom: Random(1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: GameScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Козёл по-восемь'), findsOneWidget);
    expect(find.byType(ScoreBarWidget), findsOneWidget);
    expect(find.text('Раунд 1'), findsOneWidget);
    expect(find.textContaining('Мы:'), findsOneWidget);
    expect(find.textContaining('Они:'), findsOneWidget);
    expect(find.byType(HandWidget), findsOneWidget);
    expect(find.byType(TrickAreaWidget), findsOneWidget);
    expect(find.byType(OpponentHandWidget), findsNWidgets(3));
    expect(find.text('ваш ход'), findsOneWidget);

    // В шапке шестёрок нет.
    final scoreBar = find.byType(ScoreBarWidget);
    expect(
      find.descendant(of: scoreBar, matching: find.byType(PenaltySixesWidget)),
      findsNothing,
    );

    // На поле — две стопки шестёрок с подписями «Они» / «Мы».
    expect(find.byType(PenaltySixesWidget), findsNWidgets(2));
    expect(find.byKey(const ValueKey('field-sixes-they')), findsOneWidget);
    expect(find.byKey(const ValueKey('field-sixes-us')), findsOneWidget);

    final theyWidget = tester.widget<PenaltySixesWidget>(
      find.byKey(const ValueKey('field-sixes-they')),
    );
    final usWidget = tester.widget<PenaltySixesWidget>(
      find.byKey(const ValueKey('field-sixes-us')),
    );
    expect(theyWidget.stacked, isTrue);
    expect(usWidget.stacked, isTrue);
    expect(theyWidget.label, 'Они');
    expect(usWidget.label, 'Мы');

    // Кучки очков раунда на поле.
    expect(find.byType(RoundPointsPileWidget), findsNWidgets(2));
    expect(find.byKey(const ValueKey('round-points-us')), findsOneWidget);
    expect(find.byKey(const ValueKey('round-points-they')), findsOneWidget);

    final usPoints = tester.widget<RoundPointsPileWidget>(
      find.byKey(const ValueKey('round-points-us')),
    );
    final theyPoints = tester.widget<RoundPointsPileWidget>(
      find.byKey(const ValueKey('round-points-they')),
    );
    final (expectedUs, expectedThey) = controller.getRoundPoints();
    expect(usPoints.points, expectedUs);
    expect(theyPoints.points, expectedThey);
    expect(usPoints.label, 'Мы');
    expect(theyPoints.label, 'Они');
    expect(usPoints.points, 0);
    expect(theyPoints.points, 0);
  });

  testWidgets('GameScreen: при штрафах 3:3 field-sixes рендерят по 3 видимых значка',
      (tester) async {
    final controller = GameController(
      botDelay: Duration.zero,
      trickPause: Duration.zero,
      roundPause: Duration.zero,
      random: Random(1),
      suitRandom: Random(1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: GameScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    controller.debugSetPenaltyTotals(3, 3);
    await tester.pumpAndSettle();

    final they = tester.widget<PenaltySixesWidget>(
      find.byKey(const ValueKey('field-sixes-they')),
    );
    final us = tester.widget<PenaltySixesWidget>(
      find.byKey(const ValueKey('field-sixes-us')),
    );
    expect(they.penalty, 3);
    expect(us.penalty, 3);
    expect(they.visibleBrightPips, 3);
    expect(us.visibleBrightPips, 3);
  });
}
