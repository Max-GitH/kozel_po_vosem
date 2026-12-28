[REPORT-ID]: REPORT-DEV-003
[ПО TZ]: TZ-DEV-003
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Реализована модель раздающего и фазовая раздача (3 → пауза → 2+3):
   - FirstThreeResult (hands 4×3, dealerIndex, trumpChooserIndex = (dealer+1)%4, remainingDeck 20);
   - dealFirstThree(deck, dealerIndex) в services/dealer.dart — по одной карте по кругу от (dealer+1)%4, 3 круга;
   - completeDeal(firstThree, TrumpChoice) — досдача 2+3 по кругу от (dealer+1)%4;
   - Declared(suit): trumpSuit = suit, trumpSource = declared, flippedCard = null, praiseByTeam = chooserTeam;
   - Refused: последняя карта раздачи (8-я карта раздающего) лицом вверх, её масть = trumpSuit, trumpSource = dealerLastCard, flippedCard = эта карта, карта остаётся в руке dealer, praiseByTeam = dealerTeam;
   - DealResult содержит hands (4×8), dealerIndex, trumpChooserIndex, trumpSuit, trumpSource, flippedCard, praiseByTeam.
2. Введены типы: TrumpChoice (sealed: Declared / Refused), TrumpSource (declared, dealerLastCard).
3. Реализовано правило 60:60 (вариант A): RoundResult.isSixtySixty; при 60:60 ApplyPenalty начисляет +1 раздающей команде, таблица 1/2/3/4/6 не применяется.
4. Обновлена семантика штрафов: PenaltyInput использует praiseByTeam (team index); «хвалил соперник» = praiseByTeam != loserTeam, «хвалили вы» = praiseByTeam == loserTeam; таблица 1/2/3/4 и 6 (без взяток) сохранена; 60:60 → +1 раздающему.
5. Реализованы use cases раунда: StartGame, DealFirstThree, CompleteDeal, PlayCard, ResolveTrick, CalculateRoundScore, ApplyPenalty, RotateDealer.
6. Удалён мёртвый код: entities/player.dart, entities/trick.dart, entities/team.dart, usecases/deal_cards.dart. Обновлены round_state.dart, game_state.dart и data-заглушка GameRepositoryImpl; grep подтвердил отсутствие ссылок.
7. Тесты: обновлены deal_test, game_state_test, round_and_penalty_test; добавлены round_usecases_test и full_round_integration_test (полный цикл раунда), тест Deck.shuffled с Random(seed).
8. Создан docs/adr/0003-trump-and-dealer.md.

[ПОКРЫТИЕ]:
Общий line coverage по lib/features/game/domain/**: 289/303 = 95.4% (цель ≥ 80% выполнена).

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
- services/dealer.dart               52/55  (94.5%)
- services/trick_rules.dart           8/9   (88.9%)
- usecases/apply_penalty.dart        16/16  (100.0%)
- usecases/calculate_round_score.dart 5/6   (83.3%)
- usecases/complete_deal.dart        16/16  (100.0%)
- usecases/deal_first_three.dart      8/8   (100.0%)
- usecases/play_card.dart            19/20  (95.0%)
- usecases/resolve_trick.dart        27/29  (93.1%)
- usecases/rotate_dealer.dart         7/7   (100.0%)
- usecases/start_game.dart            6/6   (100.0%)
TOTAL domain: 289/303 (95.4%)

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- flutter analyze
  → No issues found! (ran in 9.1s)
- flutter test --coverage
  → 00:02 +36: All tests passed!
- Подсчёт coverage/lcov.info по domain
  → TOTAL domain: 289/303 (95.4%)
- ls -1 корня проекта
  → LICENSE, README.md, analysis_options.yaml, android/, build/, coverage/, docs/, ios/, kozel_po_vosem.iml, lib/, linux/, macos/, pubspec.lock, pubspec.yaml, test/, web/, windows/
  (coverage/ в .gitignore; посторонних файлов в корне нет)

[ПРОВЕРКИ]:
- Dealer/фазовая раздача/отказ/flippedCard/trumpSource/praiseByTeam — реализованы и покрыты тестами.
- 60:60 → +1 раздающему; таблица штрафов при 60:60 не применяется — покрыто.
- Штрафы по новой семантике praiseByTeam (6 сценариев + 60:60) — покрыто.
- Use cases раунда + интеграционный тест полного раунда (старт → 3 → объявление → досдача → 8 взяток → счёт → штраф → ротация) — зелёные.
- player.dart / trick.dart / team.dart / deal_cards.dart удалены; grep и analyze подтверждают отсутствие ссылок.
- domain не импортирует Flutter.
- В корне проекта нет посторонних файлов.

[ПРОБЛЕМЫ И РИСКИ]:
- В процессе были точечные правки: опечатка teamBWin → teamBWon в use case apply_penalty, удаление неиспользуемого импорта/переменной; после исправлений analyze/test зелёные.
- Непокрытые строки (14 из 303) — в основном защитные ветки (RangeError/ArgumentError) в deck/dealer/round_result/play_card/resolve_trick и одна ветка round_state.copyWith; на доменные правила не влияют.

[ОТКРЫТЫЕ ВОПРОСЫ]:
1. Допущения из ADR-0003 (чередующаяся посадка A/B/A/B, ротация раздающего (dealer+1)%4, любая масть для объявления) — подтвердить у Product Owner; при изменении обновить ADR и тесты.

[АРТЕФАКТЫ / ПУТИ]:
- lib/features/game/domain/entities/{trump_choice,first_three_result,deal_result,round_result,penalty,round_state,game_state,deck,card,rank,suit}.dart
- lib/features/game/domain/services/{dealer,trick_rules}.dart
- lib/features/game/domain/usecases/{start_game,deal_first_three,complete_deal,play_card,resolve_trick,calculate_round_score,apply_penalty,rotate_dealer}.dart
- test/features/game/domain/{deal,deck_and_points,game_state,round_and_penalty,round_usecases,full_round_integration,trick_rules}_test.dart
- docs/adr/0003-trump-and-dealer.md
- Удалены: entities/player.dart, entities/trick.dart, entities/team.dart, usecases/deal_cards.dart

[ПОДТВЕРЖДЕНИЕ]: Git-операции не выполнялись; в корне проекта нет посторонних файлов.

[СЛЕДУЮЩИЙ ШАГ]: Передать REPORT-DEV-003 в Git Assistant для commit/push (TZ-GIT).
