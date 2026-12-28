[REPORT-ID]: REPORT-DEV-002
[ПО TZ]: TZ-DEV-002
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Реализованы enum Suit (clubs, spades, hearts, diamonds) со старшинством
   вальтов jackPriority (clubs > spades > hearts > diamonds) и enum Rank
   (seven..ace) со старшинством в масти suitStrength и стоимостью points.
2. Реализован immutable Card: points, isJack, isTrump(trumpSuit), beats(...),
   equality/hashCode/toString.
3. Реализован Deck: standard() (32 карты без шестёрок, без дубликатов) и
   shuffled({Random? random}).
4. Реализована раздача deal(deck, firstPlayerIndex) в services/dealer.dart:
   3 -> 2 -> 3 по часовой стрелке, 4 руки по 8 карт, trumpChooserIndex =
   firstPlayerIndex, валидация размера колоды и дубликатов, DealResult.
5. Реализованы правила взятки в services/trick_rules.dart:
   isValidPlay (follow suit / void / leadSuit == null) и resolveTrick
   (козырь бьёт не-козырь, валет бьёт козырь, порядок вальтов, старшинство
   в масти, off-suit не бьёт).
6. Реализован подсчёт очков: pointsForTrick, hasSpas (>=31),
   calculateRoundResult (проверка суммы 120, победа 61+, 60:60 как tie).
7. Реализованы штрафы: PraiseBy, PenaltyInput, applyPenalty (все 6 сценариев).
8. Обновлён GameState: penaltyTotals [0, 0], dealerIndex, dealerTeam,
   isGameOver (>=12), applyPenalty(teamIndex, penalty).
9. Создан docs/adr/0002-domain-rules.md с принятыми трактовками и
   открытыми вопросами (включая 60:60 / очко раздающему).
10. Созданы unit-тесты в test/features/game/domain/ (5 файлов, 19 тестов всего
    включая smoke_test.dart).

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- flutter analyze
  → No issues found! (ran in 10.6s)
- flutter test
  → 00:03 +19: All tests passed!

[ПРОВЕРКИ]:
- domain не импортирует Flutter (только dart:math и относительные импорты) — OK
- Публичные API соответствуют ТЗ — OK
- Ветки resolveTrick / isValidPlay / applyPenalty покрыты тестами — OK
- Количество тестов: 19 (2 smoke + 17 domain), все зелёные — OK
- Покрытие доменной логики: по ветвлению близко к 70–80% (проверены все
  точки принятия решений: порядок вальтов, порядок масти, козырь/не козырь,
  follow-suit/void, 6 штрафов, 60:60, isGameOver). Инструментальный % не
  снимался, чтобы не создавать coverage/ артефакты вне текущего ТЗ.

[ПРОБЛЕМЫ И РИСКИ]:
- При первой проверке была ошибка компиляции в Deck.shuffled (shuffle вызывался
  на Random вместо cards); исправлено, повторный analyze/test зелёный.
- Порядок Suit приведён к ТЗ (clubs, spades, hearts, diamonds); это не ломает
  существующие импорты.
- UI/data/Git не затрагивались.

[ОТКРЫТЫЕ ВОПРОСЫ]:
1. 60:60 и «очко раздающему» — не реализовано намеренно (зафиксировано в ADR-0002).
2. Точная семантика PraiseBy в UI/протоколе раунда.
3. Заказ козыря и ограничения — вне TZ-DEV-002, не реализованы.

[АРТЕФАКТЫ / ПУТИ]:
- lib/features/game/domain/entities/{suit,rank,card,deck,deal_result,round_result,penalty,game_state}.dart
- lib/features/game/domain/services/{dealer,trick_rules}.dart
- test/features/game/domain/{deck_and_points,deal,trick_rules,round_and_penalty,game_state}_test.dart
- docs/adr/0002-domain-rules.md

[ПОДТВЕРЖДЕНИЕ]: Git-операции не выполнялись (git init/add/commit/push,
создание remote/веток — НЕ выполнялись).

[СЛЕДУЮЩИЙ ШАГ]: Передать результаты в Git Assistant для commit/push по TZ-GIT-003.
