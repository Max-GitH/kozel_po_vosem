[REPORT-ID]: REPORT-DEV-004
[ПО TZ]: TZ-DEV-004
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Удалён fallback в apply_penalty:
   - выделена функция decidePenalty(GameState) -> PenaltyDecision(teamIndex, penalty);
   - при не 60:60 и round.praiseByTeam == null бросается StateError('praiseByTeam must be set before applying penalty');
   - подстановка dealerTeam удалена; ApplyPenalty использует decidePenalty.
2. Модель окончания игры:
   - добавлен entities/game_result.dart: GameEndReason (penaltyLimit, other), GameResult (winnerTeam, loserTeam, finalPenalties, roundsPlayed, reason);
   - buildGameResult(GameState): winnerTeam = 1 - loserTeam; loserTeam — команда, достигшая 12; при одновременном >=12:
     * проигрывает команда с большим penaltyTotals;
     * при равенстве — раздающая команда (dealerIndex % 2);
   - если ни одна команда не достигла 12 — StateError.
3. Game loop:
   - usecases/play_round.dart: RoundInput (deck, trumpChoice, optional cardSelector), RoundOutcome (state, roundResult, penalty, penalizedTeam, isGameOver, gameResult);
     * PlayRound: dealFirstThree → completeDeal → 8 взяток (PlayCard + ResolveTrick) → CalculateRoundScore → decidePenalty → applyPenalty;
     * при isGameOver — buildGameResult, dealer НЕ ротируется;
     * иначе — RotateDealer, isGameOver=false, gameResult=null;
     * повторный вход при уже оконченной игре — StateError.
   - usecases/play_game.dart: PlayGame(maxRounds=100)(initialState, inputProvider) → GameResult;
     * цикл PlayRound до isGameOver;
     * защита от бесконечного цикла: при rounds >= maxRounds — StateError;
     * если initialState уже окончен — сразу buildGameResult.
4. ADR-0004 docs/adr/0004-game-loop-and-ending.md:
   - игровой цикл, правило окончания (первая команда с 12 проигрывает);
   - трактовка одновременного достижения 12 (больше штрафов → проигрывает; при равенстве — раздающая команда);
   - защита от бесконечного цикла (maxRounds=100);
   - обязательность praiseByTeam, StateError при null; ссылка на ADR-0003;
   - открытый вопрос по трактовке одновременного 12.
5. Тесты:
   - game_loop_test.dart (новый): StateError без praiseByTeam; PlayRound нормальный (ротация раздающего, penaltyTotals); PlayRound до 12 (isGameOver, dealer не ротируется); PlayRound 60:60 (+1 раздающему); PlayGame победа A; PlayGame победа B; PlayGame защита от бесконечного цикла (maxRounds=1 → StateError); buildGameResult одновременного >=12 и неоконченной игры.
   - Существующие тесты (39) сохранены и зелёные.

[ПОКРЫТИЕ]:
TOTAL domain: 356/375 = 94.9% (цель ≥ 85% выполнена).

По файлам:
- entities/card.dart                 23/23  (100.0%)
- entities/deck.dart                  8/9   (88.9%)
- entities/deal_result.dart           3/3   (100.0%)
- entities/first_three_result.dart    5/5   (100.0%)
- entities/game_result.dart          17/18  (94.4%)   <-- новый
- entities/game_state.dart           16/16  (100.0%)
- entities/penalty.dart              11/12  (91.7%)
- entities/rank.dart                 17/18  (94.4%)
- entities/round_result.dart         18/20  (90.0%)
- entities/round_state.dart          16/17  (94.1%)
- entities/suit.dart                  5/5   (100.0%)
- entities/trump_choice.dart          3/3   (100.0%)
- services/dealer.dart               52/55  (94.5%)
- services/trick_rules.dart           8/9   (88.9%)
- usecases/apply_penalty.dart        20/20  (100.0%)  <-- fallback удалён
- usecases/calculate_round_score.dart 5/6   (83.3%)
- usecases/complete_deal.dart        16/16  (100.0%)
- usecases/deal_first_three.dart      8/8   (100.0%)
- usecases/play_card.dart            19/20  (95.0%)
- usecases/play_game.dart            12/14  (85.7%)   <-- новый
- usecases/play_round.dart           34/36  (94.4%)   <-- новый
- usecases/resolve_trick.dart        27/29  (93.1%)
- usecases/rotate_dealer.dart         7/7   (100.0%)
- usecases/start_game.dart            6/6   (100.0%)
TOTAL domain: 356/375 (94.9%)

[ВЫДЕРЖКИ ИЗ ADR-0004]:
- "Если игра не окончена — RotateDealer: dealerIndex = (dealerIndex + 1) % 4, номер раунда +1. Если игра окончена — раздающий НЕ ротируется, формируется GameResult."
- "Команда, первой достигшая 12 штрафных очков, проигрывает (loserTeam). Победитель — другая команда (winnerTeam = 1 - loserTeam)."
- "Если обе команды достигли >= 12 в одном раунде: проигрывает команда с большим значением штрафных очков; если значения равны — проигрывает раздающая команда (dealerIndex % 2)."
- "PlayGame принимает maxRounds (по умолчанию 100). Если игра не завершилась за maxRounds раундов — бросается StateError."
- "Fallback round.praiseByTeam ?? dealerTeam в apply_penalty удалён. decidePenalty требует non-null round.praiseByTeam; при null (и если это не 60:60) бросает StateError."
- "Атрибуция хвалы — по ADR-0003: praiseByTeam = команда хвалящего (trumpChooser = (dealer+1)%4) в обоих случаях (Declared и Refused)."

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- flutter analyze → No issues found! (ran in 9.6s)
- flutter test --coverage → 00:03 +47: All tests passed!
- Подсчёт coverage/lcov.info по domain → TOTAL domain: 356/375 (94.9%)
- ls -1 корня проекта → LICENSE, README.md, analysis_options.yaml, android/, build/, coverage/, docs/, ios/, kozel_po_vosem.iml, lib/, linux/, macos/, pubspec.lock, pubspec.yaml, test/, web/, windows/
  (посторонних файлов в корне нет; coverage/ в .gitignore)

[ПРОБЛЕМЫ И РИСКИ]:
- В game_loop_test.dart первая версия дала 3 warning'а (неиспользуемый импорт/переменные) и некорректный селектор карт в 60:60; тест перезаписан: селекторы учитывают isValidPlay, счётчик ходов привязан к ~/4 и %4. Повторный analyze/test зелёный.
- Непокрытые строки (19 из 375) — в основном защитные ветки (RangeError/ArgumentError/StateError) и редкие copyWith-ветки; правила не затронуты.

[ОТКРЫТЫЕ ВОПРОСЫ]:
1. Трактовка одновременного достижения 12 (больше штрафов → проигрывает; при равенстве — раздающая команда) зафиксирована в ADR-0004; подтвердить у Product Owner. При изменении — обновить ADR-0004, buildGameResult и game_loop_test.

[ПОДТВЕРЖДЕНИЕ]: Git-операции не выполнялись; в корне проекта нет посторонних файлов.

[СЛЕДУЮЩИЙ ШАГ]: Передать REPORT-DEV-004 в Git Assistant для commit/push (TZ-GIT).