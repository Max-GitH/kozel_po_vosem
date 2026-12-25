[REPORT-ID] REPORT-DEV-003A.txt
[REPORT-ID]: REPORT-DEV-003A
[ПО TZ]: TZ-DEV-003A
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. В services/dealer.dart (completeDeal) атрибуция хвалы при отказе исправлена:
   Refused → praiseByTeam = trumpChooserIndex % 2 (команда хвалящего),
   а не dealerIndex % 2. Declared без изменений (уже chooserTeam).
   trumpSource = dealerLastCard, flippedCard, trumpSuit = масть перевёрнутой
   карты сохранены без изменений.
2. docs/adr/0003-trump-and-dealer.md обновлён: добавлена дословная формулировка
   «praiseByTeam = команда хвалящего (trumpChooser = (dealer+1)%4) в обоих
   случаях: Declared и Refused. Отказ не переносит атрибуцию хвалы на
   раздающего.»; прежняя формулировка про dealerTeam при Refused удалена.
   Статус: «Принято — 2026 (TZ-DEV-003, уточнено TZ-DEV-003A)».
3. Тесты обновлены:
   - deal_test.dart: Refused → praiseByTeam = chooserTeam (dealer 2 → chooser 3 → team 1);
   - round_usecases_test.dart: CompleteDeal Refused (dealer 1 → chooser 2 → team 0) ожидает praiseByTeam == 0;
   - добавлен refused_praise_test.dart:
     * Refused для dealer 0..3 → praiseByTeam == chooserTeam != dealerTeam;
     * штрафы при Refused с praiseByTeam = chooserTeam: 1 и 2 сценарии;
     * 60:60 + Refused → +1 раздающему независимо от praiseByTeam.
4. Пересчитано покрытие и прогнаны проверки.

[ПОКРЫТИЕ]:
TOTAL domain: 289/303 = 95.4% (цель ≥ 80% выполнена).
По файлам:
- entities/card.dart                 23/23  (100.0%)
- entities/deck.dart                  8/9   (88.9%)
- entities/deal_result.dart           3/3   (100.0%)
- entities/first_three_result.dart    5/5   (100.0%)
- entities/game_state.dart           16/16  (100.0%)
- entities/penalty.dart              11/12  (91.7%)
- entities/rank.dart                 17/18  (94.4%)
- entities/round_result.dart         18/20  (90.0%)
- entities/round_state.dart          16/17  (94.1%)
- entities/suit.dart                  5/5   (100.0%)
- entities/trump_choice.dart          3/3   (100.0%)
- services/dealer.dart               52/55  (94.5%)   <-- изменён
- services/trick_rules.dart           8/9   (88.9%)
- usecases/apply_penalty.dart        16/16  (100.0%)
- usecases/calculate_round_score.dart 5/6   (83.3%)
- usecases/complete_deal.dart        16/16  (100.0%)   <-- использует исправленный completeDeal
- usecases/deal_first_three.dart      8/8   (100.0%)
- usecases/play_card.dart            19/20  (95.0%)
- usecases/resolve_trick.dart        27/29  (93.1%)
- usecases/rotate_dealer.dart         7/7   (100.0%)
- usecases/start_game.dart            6/6   (100.0%)
TOTAL domain: 289/303 (95.4%)

[ВЫДЕРЖКА ИЗ ADR-0003]:
«praiseByTeam = команда хвалящего (trumpChooser = (dealer+1)%4) в обоих случаях: Declared и Refused. Отказ не переносит атрибуцию хвалы на раздающего.»

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- flutter analyze → No issues found! (ran in 9.4s)
- flutter test --coverage → 00:03 +39: All tests passed!
- Подсчёт coverage/lcov.info по domain → TOTAL domain: 289/303 (95.4%)
- ls -1 корня проекта → LICENSE, README.md, analysis_options.yaml, android/, build/, coverage/, docs/, ios/, kozel_po_vosem.iml, lib/, linux/, macos/, pubspec.lock, pubspec.yaml, test/, web/, windows/
  (посторонних файлов в корне нет; coverage/ в .gitignore)

[ПРОБЛЕМЫ И РИСКИ]:
- Нет. Публичные API не менялись; изменена только семантика praiseByTeam при Refused.
- Fallback `round.praiseByTeam ?? dealerTeam` в usecase apply_penalty оставлен для юнит-сценариев без completeDeal; в реальном потоке praiseByTeam всегда задан (chooserTeam).

[ПОДТВЕРЖДЕНИЕ]: Git-операции не выполнялись; в корне проекта нет посторонних файлов.

[СЛЕДУЮЩИЙ ШАГ]: Передать REPORT-DEV-003A в Git Assistant для commit/push по TZ-GIT.





