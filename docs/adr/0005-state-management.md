# ADR-0005: State management и MVP UI

## Статус
Принято — 2026 (TZ-DEV-005).

## Решение
Используем `ChangeNotifier` + `ListenableBuilder`:
- `GameController extends ChangeNotifier` в `presentation/controllers/`;
- экран слушает через `ListenableBuilder(listenable: controller, ...)`;
- контроллер оркестрирует доменные use cases, не содержит бизнес-правил.

## Почему не riverpod / bloc / provider / get_it
- MVP с одним экраном и одним «человеком» (seat 0); внешние пакеты не нужны.
- Домен уже независим (Clean Architecture); смена state management позже не затронет domain.
- Запрещено ТЗ и ADR-0001/0005; меньше зависимостей — проще CI.

## GameController
- Держит `GameState`, `GameResult?`, `message`, признак ожидания хода игрока, победителя текущей взятки, результат раунда.
- Задержки инъектируются в конструктор:
  - `botDelay = Duration(milliseconds: 500)`
  - `trickPause = Duration(milliseconds: 800)`
  - `roundPause = Duration(milliseconds: 800)`
  В unit-тестах передаётся `Duration.zero`.
- Методы: `startNewGame()`, `startRound()`, `getPlayerHand()`, `getSeatHandCount(seat)`, `getTrumpSuit()`, `getTrumpSource()`, `getFlippedCard()`, `isPlayerTrumpChooser()`, `applyTrumpChoice(TrumpChoice)`, `playPlayerCard(Card) -> PlayResult`, `getCurrentTrick()`, `getWhoseTurn()`, `getPenaltyTotals()`, `getRoundNumber()`, `getGameResult()`, `restart()`.
- Посадка: seat 0 — игрок, seat 2 — партнёр (напротив), seat 1 и 3 — соперники. Раздающий ротируется `(dealer+1)%4`; хвалящий `(dealer+1)%4`.

## PlayResult — презентационный тип
- `sealed class PlayResult`; `final class PlayOk extends PlayResult`; `final class PlayInvalid extends PlayResult { final String reason; }`.
- Доменные типы в UI не протекают; валидация через `isValidPlay` из domain.

## Ранги и масти в UI
- Русские обозначения рангов: 7, 8, 9, 10, В (валет), Д (дама), К (король), Т (туз).
- Масти: ♣ ♠ ♥ ♦; ♥ ♦ — красные, ♣ ♠ — чёрные.
- Валет помечается как особая карта (всегда козырь).

## Ограничения MVP
- Один игрок (seat 0), боты случайные (random из допустимых).
- Без анимаций карт, звука, сети, сохранений, сложного AI.
