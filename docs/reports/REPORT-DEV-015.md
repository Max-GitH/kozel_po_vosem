[REPORT] TZ-DEV-015 — DONE
Проект: C:\dev\kozel_po_vosem
Терминал: Git Bash (MINGW64)
Дата: 2027-01-02

ЦЕЛЬ:
Починить PenaltySixesWidget (stacked) на поле: при штрафе P > 0
показывать значки по физической модели (P=1..5 приоткрытие нижней;
P=6 переворот передней; P=7..12 передняя лицом + приоткрытие нижней;
>12 клэмп 12).

ИЗМЕНЁННЫЕ ФАЙЛЫ:
- lib/features/game/presentation/widgets/penalty_sixes_widget.dart
- lib/features/game/presentation/controllers/game_controller.dart
  (только тестовый хук @visibleForTesting debugSetPenaltyTotals)
- test/features/game/presentation/widgets/penalty_sixes_stack_test.dart
  (+3 теста: P=3 видимые, P=9 видимые, P=12 видимые; +хелпер
  _visibleBrightOnBottom)
- test/features/game/presentation/widgets/game_screen_test.dart
  (+1 тест: штрафы 3:3 → field-sixes 3 и 3, visibleBrightPips=3)

ДИАГНОСТИКА:
1) GameScreen передаёт актуальные штрафы: theirPenalty/ourPenalty =
   getPenaltyTotals() (teamA/teamB), stacked: true, ключи
   field-sixes-they / field-sixes-us — всё корректно.
2) z-order/позиции: кучки очков раунда (TZ-DEV-014) находятся в
   _PlayerArea (зелёная зона над рукой), шестёрки — в _TableArea
   (верх-лево / низ-право). Пересечения нет. Сломано не TZ-DEV-014.
3) Причина бага — в _buildStack: при _revealed передняя карта
   рисовалась в (0,0) ПОВЕРХ нижней, а нижняя лежала в
   (stackOffset, stackOffset) под ней. При offset 8dp нижняя была
   почти полностью закрыта передней, её значки не видны (виден лишь
   8dp-уголок). При P=3 (2 строки пипов) — полностью под передней.
4) Старые тесты DEV-007 считали PenaltyPip.bright в дереве виджетов,
   а не фактическую видимость, поэтому «6 + 3» проходило.

ЧТО СДЕЛАНО:
- _buildStack переписан на настоящее «приоткрытие»:
  * нижняя карта лицом — в (0,0) внизу стопки;
  * передняя карта сдвинута вниз на revealHeight = cardPad +
    visibleBottomRows * rowHeight, где visibleBottomRows =
    (bottomBright + 1) ~/ 2, rowHeight = (cardHeight - 2*cardPad)/3;
  * итог: при P=1..5 передняя (рубашкой) приоткрывает нижнюю ровно
    настолько, чтобы все P ярких значков были видны; при P=7..12
    передняя (лицом, 6) приоткрывает нижнюю на (P-6) значков;
    при P=6 нижняя не рисуется (передняя лицом закрывает);
    при P=0 нижняя не рисуется (только рубашка); P>12 — клэмп 12.
- Добавлен геттер visibleBrightPips = topBright + (bottomVisible ?
  bottomBright : 0) для тестов/контроля.
- Добавлен @visibleForTesting debugSetPenaltyTotals(int, int) в
  GameController (только тестовый хук; прод-поведение не менялось).
- Домен не изменялся; row-режим (stacked:false) не тронут.
- Цвета значков ♥♦ красные, ♣♠ чёрные — как было (PenaltyPip).
- Заполнение построчно (слева-направо, сверху-вниз) — сохранено.

ТЕСТЫ:
- penalty_sixes_stack_test.dart: было 6, стало 9.
  Прежние (P=0,3,6,9,12,14) зелёные; добавлены:
  * P=3: _visibleBrightOnBottom == 3 (геометрия: пипы не под
    передней) и visibleBrightPips == 3;
  * P=9: _visibleBrightOnBottom == 3, _brightOnTop == 6,
    visibleBrightPips == 9;
  * P=12: visibleBrightPips == 12.
- game_screen_test.dart: +1 тест (штрафы 3:3 через
  debugSetPenaltyTotals → field-sixes 3 и 3, visibleBrightPips = 3).
  Прежний тест «стол, шапка без шестёрок, 2 стопки» зелёный.
- flutter analyze: No issues found! (0 issues).

ПОКРЫТИЕ (flutter test --coverage + awk):
domain: 361/379 = 95.3% (24 files)
total: 1255/1393 = 90.1% (34 files)

РУЧНАЯ ПРОВЕРКА (эмулятор Medium_Phone_API_37.0):
- shot_70_sixes_0.png: раунд 1, штрафы 0:0 — обе стопки только
  рубашками, значков нет.
- shot_74_sixes_3.png: раунд 2, «Мы: 3» — стопка «Мы»: передняя
  рубашкой, приоткрыта нижняя с 3 яркими значками ♥ (4-й приглушён).
- shot_75_sixes_high.png: раунд 5, «Мы: 8 / Они: 1» — «Мы»: передняя
  6♦ лицом (жёлтая рамка) + приоткрыта нижняя с 2 ♥; «Они»: передняя
  рубашкой, нижняя с 1 ♠.
- shot_76_sixes_12_gameover.png: раунд 6, «Мы: 12 / Они: 3» — «Мы»:
  нижняя 6♥ (6) + передняя 6♦ лицом (6) = 12; «Они»: 3 ♠.
- Overflow/наложений нет; шестёрки не перекрываются кучками очков
  раунда (TZ-DEV-014), рукой и взяткой.
  Покрыты диапазоны 0, 1..5 (1 и 3), 7..12 (8 и 12), клэмп 12;
  P=9 дополнительно проверен юнит-тестами (видимых 6+3).

ОГРАНИЧЕНИЯ:
- Домен НЕ изменялся; пакеты/pubspec/ci.yml/data-слой не тронуты.
- Git-операции не выполнялись; временное — в C:\dev\_tmp.
- Анимаций нет (MVP по ADR-0006).

ПРИМЕЧАНИЯ:
- ADR-0006 не менялся: реализация приведена в соответствие с уже
  принятой физической моделью (P=0 рубашка; 1..5 приоткрытие;
  6 переворот; 7..12 передняя лицом + приоткрытие; >12 клэмп 12).
- Скриншоты: C:\dev\_tmp\shot_70_sixes_0.png, shot_74_sixes_3.png,
  shot_75_sixes_high.png, shot_76_sixes_12_gameover.png.
