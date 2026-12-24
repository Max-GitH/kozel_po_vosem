import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kozel_po_vosem/features/game/presentation/controllers/game_controller.dart';
import 'package:kozel_po_vosem/features/game/presentation/screens/game_screen.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/hand_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/opponent_hand_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/score_bar_widget.dart';
import 'package:kozel_po_vosem/features/game/presentation/widgets/trick_area_widget.dart';
import 'package:material_ui/material_ui.dart' hide Card;

void main() {
  testWidgets('GameScreen собирается и отображает стол', (tester) async {
    final controller = GameController(
      botDelay: Duration.zero,
      trickPause: Duration.zero,
      roundPause: Duration.zero,
      random: Random(1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: GameScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Козёл по-восемь'), findsOneWidget);
    expect(find.byType(ScoreBarWidget), findsOneWidget);
    expect(find.text('Раунд 1'), findsOneWidget);
    expect(find.byType(HandWidget), findsOneWidget);
    expect(find.byType(TrickAreaWidget), findsOneWidget);
    expect(find.byType(OpponentHandWidget), findsNWidgets(3));
    expect(find.text('ваш ход'), findsOneWidget);
    expect(controller.isWaitingForPlayer, isTrue);
    expect(controller.getWhoseTurn(), 0);
  });
}
