[REPORT-ID]: REPORT-DEV-005
[ПО TZ]: TZ-DEV-005
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. State management (Блок 1, проверен):
   - docs/adr/0005-state-management.md;
   - presentation/controllers/game_controller.dart: ChangeNotifier + ListenableBuilder, без riverpod/bloc/provider/get_it;
   - PlayResult (sealed): PlayOk / PlayInvalid;
   - задержки: botDelay=500ms, trickPause=800ms, roundPause=800ms (в unit-тестах Duration.zero);
   - оркестрация: старт игры/раунда, выбор козыря ботом, ходы ботов, resolve взятки, подсчёт/штраф, переход раунда, GameResult.
2. UI-виджеты (Блок 2):
   - widgets/card_widget.dart: лицо/рубашка, русские ранги 7 8 9 10 В Д К Т, масти ♣♠♥♦ (♥♦ красные), пометка валета «КОЗ», приглушение невалидных (Opacity 0.35), onTap только для faceUp;
   - widgets/opponent_hand_widget.dart: рубашки + счётчик, подпись, индикация хода/раздающего, горизонтально/вертикально;
   - widgets/hand_widget.dart: горизонтальный скролл, сортировка, подсветка валидных карт, enabled/selected;
   - widgets/trick_area_widget.dart: 4 позиции вокруг центра, подписи мест, подсветка победителя взятки;
   - widgets/score_bar_widget.dart: раунд, штрафы Мы/Они, козырь + источник + перевёрнутая карта, раздающий/хвалящий;
   - widgets/praise_dialog.dart: 4 масти + «Отказаться», showPraiseDialog(barrierDismissible:false).
3. Экран и интеграция (Блок 3):
   - screens/game_screen.dart: StatefulWidget с опциональным GameController и autoStart; ListenableBuilder; раскладка верх=партнёр(2), лево/право=соперники(1/3), центр=TrickAreaWidget, низ=HandWidget(0); ScoreBarWidget; баннер message; автоматический показ PraiseDialog при needsTrumpChoice && isPlayerTrumpChooser(); GameOver overlay с результатом и кнопкой «Новая игра»; кнопка «Новая игра» в AppBar;
   - app/app.dart: MaterialApp с GameScreen (main.dart уже импортировал app/app.dart);
   - во всех UI-файлах импорт package:material_ui/material_ui.dart hide Card (конфликт с доменным Card устранён).
4. Тесты (новые, 12 шт.; всего 59):
   - test/features/game/presentation/widgets/card_widget_test.dart (5): faceUp ранг/масть, КОЗ у валета, рубашка, Opacity 0.35, onTap faceUp/рубашка;
   - test/features/game/presentation/widgets/praise_dialog_test.dart (3): 4 масти + Отказаться, Declared(suit), Refused;
   - test/features/game/presentation/widgets/game_screen_test.dart (1): сборка экрана, наличие ScoreBar/Hand/TrickArea/3×OpponentHand, «ваш ход», isWaitingForPlayer;
   - test/features/game/presentation/controllers/game_controller_test.dart (3): startNewGame до хода игрока, выбор козыря ботом, допустимый ход бота;
   - существующие 47 доменных тестов сохранены и зелёные.
5. Проверка на эмуляторе:
   - устройство: sdk gphone64 x86 64 (emulator-5554, Android 17 API 37);
   - flutter run --no-resident -d emulator-5554 — сборка/установка/запуск успешны;
   - сыграны раунды 1–9 до конца игры (Мы 14 — Они 8, победили «Они»), проверена кнопка «Новая игра» (раунд 1, 0:0);
   - скриншоты в C:\dev\_tmp: shot_01_table.png (стол), shot_02_trick_2.png (взятка с подсветкой победителя), shot_02_trick_5.png (ход/подсветка валидных), shot_03_praise.png (диалог хвалы), shot_04_gameover.png (конец игры), shot_05_newgame.png (новая игра).

[ПОКРЫТИЕ]:
domain: 357/375 = 95.2% (24 files) — цель ≥ 85% выполнена.
total:  909/1041 = 87.3% (32 files).
Домен не изменялся (TZ-DEV-005), показатели domain сохранены/подтверждены.
Ключевые файлы domain: card 23/23 (100%), game_result 17/18 (94.4%), game_state 16/16 (100%), apply_penalty 20/20 (100%), play_round 34/36 (94.4%), play_game 12/14 (85.7%).

[ВЫДЕРЖКИ ИЗ ADR-0005]:
- State management: ChangeNotifier + ListenableBuilder; без riverpod/bloc/provider/get_it.
- GameController — только оркестрация; PlayResult — презентационный sealed: PlayOk / PlayInvalid.
- Задержки в конструкторе: botDelay=500ms, trickPause=800ms, roundPause=800ms; в unit-тестах Duration.zero.
- Посадка: seat 0 — игрок (низ), seat 2 — партнёр (верх), seat 1 и 3 — соперники (лево/право).
- UI: ранги 7,8,9,10,В,Д,К,Т; масти ♣♠♥♦; ♥♦ красные; валет помечается (всегда козырь).
- Подсветка: leadSuit==null → все валидны; иначе isValidPlay: валидные обычные, невалидные приглушены.
- Импорт UI: package:material_ui/material_ui.dart hide Card (из-за доменного Card).

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- flutter analyze → No issues found! (ran in 4.6s)
- flutter test --coverage → 00:06 +59: All tests passed!
- coverage (lcov, tr -d '\r', awk): domain 357/375 = 95.2% (24 files); total 909/1041 = 87.3% (32 files)
- flutter devices / adb devices → emulator-5554 device; sdk gphone64 x86 64 Android 17 (API 37)
- flutter run --no-resident -d emulator-5554 → Built app-debug.apk, Installed, запущено
- screencap через adb exec-out → 6 скриншотов в /c/dev/_tmp (см. выше)
- ls -1 корня → LICENSE, README.md, analysis_options.yaml, android/, build/, coverage/, docs/, ios/, kozel_po_vosem.iml, lib/, linux/, macos/, pubspec.lock, pubspec.yaml, test/, web/, windows/ (посторонних файлов нет)
- grep coverage .gitignore → строки 34 (/coverage/) и 58 (coverage/)

[ПРОБЛЕМЫ И РИСКИ]:
- Замечание по правилам игры (обнаружено на эмуляторе): при leadSuit == null (первый ход взятки) доменный isValidPlay возвращает true для любой карты, включая козырь/валета; бот первым ходом пошёл К♣ при козыре ♣ (shot_01_table/shot_02). В рамках TZ-DEV-005 домен не менялся (handoff: домен не менять). Требуется решение архитектора: (а) запретить козырь/валета при leadSuit == null, если в руке есть некозырные карты; (б) уточнить, действует ли запрет только на первый ход взятки или всегда при наличии некозырных; (в) распространяется ли на игрока и ботов. После решения — отдельное ТЗ на правку trick_rules/isValidPlay + тесты + UI/бот.
- При ручном тестировании на эмуляторе в раунде 7 показалось, что «все карты невалидны» — фактически это не баг: козырь ♦, лид 9♦, а ♦ в отсортированной руке уходят за правый край горизонтального скролла; свайп влево открывает валидные карты. Можно улучшить UX (например, автоскролл к валидным картам или индикатор), но это не входило в TZ-DEV-005.
- Непокрытые строки — в основном защитные ветки (RangeError/ArgumentError/StateError) и редкие copyWith; правила не затронуты.

[ОТКРЫТЫЕ ВОПРОСЫ]:
1. Правило первого хода с козыря (см. [ПРОБЛЕМЫ И РИСКИ]) — подтвердить у архитектора и выдать следующее ТЗ.
2. Ранее открытый вопрос из REPORT-DEV-004 (трактовка одновременного достижения 12: больше штрафов → проигрывает; при равенстве — раздающая команда) остаётся на подтверждении Product Owner; на TZ-DEV-005 не влияет.

[ПОДТВЕРЖДЕНИЕ]: Git-операции не выполнялись; в корне проекта нет посторонних файлов; временные скриншоты только в C:\dev\_tmp.

[СЛЕДУЮЩИЙ ШАГ]: Передать REPORT-DEV-005 в Git Assistant для commit/push (TZ-GIT); архитектору — решение по правилу первого хода с козыря.
