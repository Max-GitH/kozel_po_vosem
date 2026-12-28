[REPORT-ID]: REPORT-DEV-006
[ПО TZ]: TZ-DEV-006
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Виджет PenaltySixesWidget (presentation/widgets/penalty_sixes_widget.dart):
   - параметры: penalty (int), suit1 (Suit), suit2 (Suit), опциональные размеры;
   - рендер 2 мини-карт (сетка 3×2 значков каждая) со значками своих мастей;
   - карта 1: ярких = min(P, 6); карта 2: ярких = max(P - 6, 0); при P > 12 клэмп до 12;
   - цвет значков по масти: ♥♦ красные (Colors.red.shade700), ♣♠ чёрные (Colors.black87); приглушённые — с alpha 0.18;
   - порядок заполнения: построчно (слева-направо, сверху-вниз);
   - маркер «переворот на 6»: рамка amber на карте 1 при P >= 6;
   - сетка через Expanded + FittedBox(scaleDown), чтобы исключить overflow при любом шрифте.
2. Интеграция в ScoreBarWidget:
   - параметры teamASuits/teamBSuits ((Suit, Suit)?) добавлены и прокинуты из GameScreen;
   - рядом с числовым счётом каждой команды выводится PenaltySixesWidget;
   - числовой счёт сохранён и показывает фактическое P; при P > 12 выводится бейдж «(+N)»;
   - уплотнены отступы/шрифты, чипы раунда/раздающего/хвалящего в горизонтальном SingleChildScrollView, блок счёта в FittedBox — overflow устранён (проверено на эмуляторе).
3. GameController (presentation/controllers/game_controller.dart):
   - добавлен инъектируемый suitRandom (по умолчанию random ?? Random());
   - поля _teamA/_teamB — пары мастей; геттеры teamASuits/teamBSuits;
   - _assignTeamSuits(): перемешивает Suit.values через suitRandom, разбивает на две пары по 2 разные масти;
   - вызов в startNewGame(); restart() делегирует в startNewGame() → перерандом;
   - доменные use cases и penaltyTotals не изменялись (только чтение).
4. ADR-0006 docs/adr/0006-score-sixes.md:
   - модель «шестёрок»: 4 шестёрки из одной колоды, по 2 разной масти на команду, непересекающиеся пары;
   - формула ярких значков: карта 1 min(P,6), карта 2 max(P-6,0), итого min(P,12);
   - случайное разбиение мастей, перерандом на «Новая игра»; инъектируемый Random;
   - presentation-only, домен не затронут; ограничения MVP (без анимаций; >12 клэмп значков, числовой счёт фактический).
5. Тесты (новые, 10 шт.; всего 69):
   - test/features/game/presentation/widgets/penalty_sixes_widget_test.dart (7): penalty 0/3/6/9/12/>12 → верное число ярких на каждой карте; клэмп 12 при 14; цвета/масти значков (♥♦ красные, ♣♠ чёрные, приглушённый цвет);
   - test/features/game/presentation/controllers/team_suits_test.dart (3): 4 масти, у команд по 2 разные, пары не пересекаются; детерминированность seeded Random на двух контроллерах; restart перерандомливает;
   - существующие 59 тестов сохранены и зелёные.

[ПОКРЫТИЕ]:
domain: 356/375 = 94.9% (24 files) — домен не менялся, цель ≥85% выполнена.
total:  990/1119 = 88.5% (33 files).
Новые файлы presentation покрыты тестами (widget-тесты PenaltySixesWidget, unit-тесты разбиения мастей).

[ВЫДЕРЖКИ ИЗ ADR-0006]:
- 4 масти разбиваются на две непересекающиеся пары по 2 разные масти: команда A (Мы) и команда B (Они).
- Разбиение случайное при старте новой игры (startNewGame/restart), через инъектируемый Random (для тестов — seeded).
- Для команды с мастями (suit1, suit2) и штрафом P: карта 1 ярких = min(P,6); карта 2 ярких = max(P-6,0); итого min(P,12).
- Числовой счёт сохраняется и показывает фактическое P (в т.ч. > 12); при P > 12 выводится (+N), значки клэмпятся до 12.
- Цвет значков по масти: ♥♦ красные, ♣♠ чёрные. Порядок заполнения: построчно (слева-направо, сверху-вниз).
- Маркер «переворот на 6»: рамка на карте 1 при P >= 6 (опционально, MVP).
- Домен не затронут; изменения только в presentation. Без анимаций сдвига/переворота (MVP).

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- flutter analyze → No issues found! (ran in 2.8s)
- flutter test --coverage → 00:06 +69: All tests passed!
- coverage (lcov, tr -d '\r', awk): domain 356/375 = 94.9% (24 files); total 990/1119 = 88.5% (33 files)
- эмулятор: emulator-5554 (sdk gphone64 x86 64, Android 17 API 37); flutter run --no-resident -d emulator-5554 — успешно
- ручная проверка: счёт 0 (shot_06_sixes_00c.png), рост значков (shot_07_sixes_progress.png — Они:2, shot_08_sixes_high.png — Они:9: 6 ярких на ♥ + 3 на ♣, рамка при P>=6), перерандом мастей на «Новая игра» (shot_09_rerandom.png: было ♦♣/♥♠ → стало ♠♥/♣♦)
- скриншоты в C:\dev\_tmp: shot_06_sixes_00c.png, shot_07_sixes_progress.png, shot_08_sixes_high.png, shot_09_rerandom.png
- ls -1 корня → LICENSE, README.md, analysis_options.yaml, android/, build/, coverage/, docs/, ios/, kozel_po_vosem.iml, lib/, linux/, macos/, pubspec.lock, pubspec.yaml, test/, web/, windows/ (посторонних файлов нет)
- новые файлы: docs/adr/0006-score-sixes.md, lib/features/game/presentation/widgets/penalty_sixes_widget.dart, test/features/game/presentation/widgets/penalty_sixes_widget_test.dart, test/features/game/presentation/controllers/team_suits_test.dart

[ПРОБЛЕМЫ И РИСКИ]:
- При первой интеграции PenaltySixesWidget в ScoreBarWidget на эмуляторе возникал overflow: сначала RIGHT OVERFLOWED BY 4.3 PIXELS (панель шире экрана), затем RIGHT OVERFLOWED BY 1.9 PIXELS внутри мини-карт (шрифт символов на Android шире тестового Ahem). Устранено: уплотнение панели, FittedBox для блока счёта, SingleChildScrollView для чипов; внутри мини-карт — Expanded + FittedBox(scaleDown) для каждого значка. Повторная проверка на эмуляторе — overflow отсутствует.
- При P > 12 числовой счёт показывает фактическое значение с бейджем «(+N)», значки клэмпятся до 12 (по ADR-0006, MVP).
- Ранее зафиксированное в REPORT-DEV-005 замечание по правилу первого хода с козыря (домен isValidPlay) остаётся на решении архитектора; в TZ-DEV-006 домен не менялся.

[ОТКРЫТЫЕ ВОПРОСЫ]:
1. Ранее открытый вопрос REPORT-DEV-005: правило первого хода с козыря (при leadSuit == null запрещать козырь/валета, если есть некозырные карты) — ожидает решения архитектора и отдельного ТЗ.
2. Ранее открытый вопрос REPORT-DEV-004: трактовка одновременного достижения 12 — на подтверждении Product Owner.

[ПОДТВЕРЖДЕНИЕ]: Git-операции не выполнялись; в корне проекта нет посторонних файлов; временные скриншоты только в C:\dev\_tmp; домен не изменялся.

[СЛЕДУЮЩИЙ ШАГ]: Передать REPORT-DEV-006 в Git Assistant для commit/push (TZ-GIT).
