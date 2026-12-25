[REPORT] TZ-DEV-008 — DONE
Проект: C:\dev\kozel_po_vosem
Терминал: Git Bash (MINGW64)
Дата: 2026-12-25

ЦЕЛЬ (из ТЗ):
Закрыть тестовый долг presentation: сценарные тесты GameController на полный
цикл «раунд -> штраф -> ротация раздающего -> конец игры» без UI.
Домен НЕ менять. Прод-поведение контроллера НЕ менять.

ЧТО СДЕЛАНО:
- Создан test/features/game/presentation/controllers/game_controller_scenarios_test.dart
  (345 строк, 6 тестов S1..S6).
- Добавленных тестовых хуков/геттеров/Random в GameController НЕТ.
  Всё уже было в контроллере:
    * конструктор: botDelay, trickPause, roundPause, Random? random, Random? suitRandom;
    * геттеры: gameState, gameResult, lastRoundResult, message, trickWinnerSeat,
      isWaitingForPlayer, needsTrumpChoice, teamASuits, teamBSuits,
      getDealerIndex(), getRoundNumber(), getPenaltyTotals(), getCurrentTrick(),
      getTrumpSuit(), getTrumpSource(), getFlippedCard(), getWhoseTurn(),
      isPlayerTrumpChooser(), isCardPlayable(), getPlayerHand();
    * методы: startNewGame(), restart(), applyTrumpChoice(TrumpChoice),
      playPlayerCard(Card) -> PlayResult;
    * типы: PlayResult sealed (PlayOk, PlayInvalid(reason));
      TrumpChoice sealed (Declared(suit), Refused());
      TrumpSource enum (declared, dealerLastCard).
- lib/ НЕ изменялся. pubspec.yaml НЕ изменялся. Домен НЕ изменялся.
- Git-операции НЕ выполнялись. В корне проекта посторонних файлов нет.

ДЕТЕРМИНИРОВАННОСТЬ:
- botDelay = trickPause = roundPause = Duration.zero;
- random: Random(seed) — боты; suitRandom: Random(seed + 1) — масти команд;
- сиды: S1=101, S2=202, S3=303, S4=404, S5=505, S6=606.

ВСПОМОГАТЕЛЬНОЕ (локально в тесте, не в lib/):
- driveUntilIdle(controller, ...) — крутит event loop через
  Future.delayed(Duration.zero), пока контроллер не остановится на ожидании
  хода/хвалы игрока, либо не сработает stopWhen / game over.
  Предохранитель: 10000 итераций -> fail с диагностикой
  (round, whoseTurn, penalties, needsTrump, playerChooser, waitingPlayer, gameResult).
- _tryPlayAnyCard(controller) — перебирает карты руки через isCardPlayable(),
  затем playPlayerCard(); PlayOk -> успех.
- Определение «бот сделал выбор»: needsTrumpChoice перешёл true -> false
  между итерациями, при этом isPlayerTrumpChooser() был false до пампа.

СЦЕНАРИИ (фактические данные прогона):
S1. Полный раунд, хвала игрока (Declared):
    playerDeclared=true, round=4.
    Проверено: playerDeclared; penaltyTotals.sum > 0; dealer = (prev+1)%4;
    roundNumber = declaredRound+1; getTrumpSuit() == Declared.suit;
    getTrumpSource() == TrumpSource.declared; getCurrentTrick().length < 4
    (разрешённый 4-карточный трюк очищен; остаток нового раунда <= 3 карт).
    PASS.

S2. Отказ игрока (Refused):
    refused=true, round=4.
    Проверено: refused; getFlippedCard() != null;
    getTrumpSuit() == flippedCard.suit;
    getTrumpSource() == TrumpSource.dealerLastCard (enum-значение в домене —
    dealerLastCard, не flipped); penaltyTotals.sum > 0; dealer = (prev+1)%4;
    roundNumber = roundWhereRefused+1; getCurrentTrick().length < 4.
    PASS.

S3. Хвала бота:
    botChose=true, trump=Suit.clubs.
    Проверено: getTrumpSuit() != null; needsTrumpChoice == false.
    PASS.

S4. Ротация раздающего (3 раунда):
    dealer0 -> +1 -> +1 -> +1 по модулю 4; roundNumber +1 после каждого раунда.
    PASS.

S5. Конец игры:
    Сыграно раундов: 9 (game over на round=9).
    penalties=(11,12): команда B >= 12 (проиграла), команда A < 12 (победила).
    Проверено: gameResult != null; (a>=12 || b>=12); isWaitingForPlayer == false.
    playPlayerCard после game over: рука после game over пуста (hand.isNotEmpty == false),
    поэтому вызов с картой из руки не выполнялся; зафиксировано фактическое
    поведение: hand empty -> проверка пропущена, напечатано
    "S5: hand empty after game over, skipping playPlayerCard check".
    Инварианты состояния после game over (penaltyTotals, roundNumber,
    currentTrick.length) не меняются — проверено до/после.
    PASS.

S6. «Новая игра» (restart):
    До restart: game over (gameResult != null).
    После restart: penaltyTotals == (0,0); roundNumber == 1;
    gameResult == null; dealer: initialDealer=0, restartedDealer=0
    (сброс к начальному значению; проверка inInclusiveRange(0,3) также проходит).
    Дополнительно: после restart игра играбельна — довели до следующего раунда.
    PASS.

МЕТРИКИ ПРОГОНА:
- flutter analyze: No issues found! (ran in 1.5s) — 0 issues.
- flutter test (новый файл, 2 прогона подряд):
    run 1: All tests passed! real 0m3.892s
    run 2: All tests passed! real 0m3.904s
  (стабильно, без флаков; < 5 сек).
- flutter test --coverage (полный набор): 88 тестов, All tests passed! (было 82 + 6 новых).
- Покрытие (awk по coverage/lcov.info, с разбором DA:line,hits):
    domain: 357/375 = 95.2% (24 files)  — без изменений;
    total:  1082/1190 = 90.9% (33 files) — было 1058/1190 = 88.9% (+24 строки).

ОГРАНИЧЕНИЯ ТЗ:
- Домен (lib/features/game/domain/**) не менялся.
- Не подключались card_game, Casual Games Toolkit, riverpod/bloc/provider/get_it, audio.
- .github/workflows/ci.yml, data-слой, pubspec.yaml не менялись.
- Прод-поведение GameController не менялось.
- Git-операции не выполнялись; файлы в корне не создавались; временное — в C:\dev\_tmp.

ПРИМЕЧАНИЯ / ОТКЛОНЕНИЯ:
- В S2 проверка источника козыря использует фактическое enum-значение домена
  TrumpSource.dealerLastCard (в handoff ранее упоминалось как "flipped").
- Проверка «трюк пуст» заменена на getCurrentTrick().length < 4, т.к. после
  разрешения раунда и инкремента roundNumber контроллер уже начинает новый раунд,
  и на столе могут быть 0..3 карты частичного трюка. Инвариант «разрешённый
  4-карточный трюк очищен» сохранён.
- Файлы REPORT-DEV-001..007 в /c/dev/_tmp отсутствовали (каталог почищен),
  поэтому формат отчёта — структурированный, по смыслу аналогичный.
