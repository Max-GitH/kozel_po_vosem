Терминал: Git Bash (MINGW64)

ЦЕЛЬ:
Показывать на игровом поле промежуточный счёт очков текущего раунда по
командам (0–120). Сброс в начале каждого раунда. Presentation + агрегация
в контроллере; домен НЕ меняли.
ИЗМЕНЁННЫЕ ФАЙЛЫ:
- lib/features/game/presentation/widgets/round_points_pile_widget.dart (new)
- lib/features/game/presentation/screens/game_screen.dart
- test/features/game/presentation/widgets/round_points_pile_widget_test.dart (new, 6)
- test/features/game/presentation/widgets/game_screen_test.dart (дополнен)

1) GameController (presentation):
  gameState.roundState.teamPoints (домен уже агрегирует очки взяток:
  ResolveTrick добавляет pointsForTrick в teamPoints[winnerIndex % 2],
  где team 0 = seat 0/2 («Мы»), team 1 = seat 1/3 («Они»)).
  доменный RoundState.teamPoints. Домен НЕ изменён.
- Сброс в (0, 0) обеспечивается доменом: RotateDealer и StartGame
  создают новый RoundState (teamPoints = [0,0] по умолчанию).
  startRound вызывает DealFirstThree, который не переносит teamPoints
  из прошлого раунда, т.к. новый раунд стартует с нового RoundState.
  Дополнительно проверено тестами: сброс при startRound, restart,
  startNewGame.

2) RoundPointsPileWidget (new):
- Параметры: points (int 0..120, клэмп), label (String), key.
- Визуал: стопка из 4 рубашек (blueGrey, скругление, тень, внутренняя
  рамка) со смещением 5dp; ниже — число очков (крупно, белый на
- Ключи задаются в GameScreen: ValueKey('round-points-us'),

3) GameScreen (presentation):
  RoundPointsPileWidget: слева «Мы» (getRoundPoints().), справа
  «Они» (getRoundPoints().). Отступы 12dp по краям, 8dp до руки.
- Не перекрывает руку, карты взятки, шестёрки на поле, руки

ТЕСТЫ:
- Новый round_points_test.dart (7):
  1) getRoundPoints до старта игры = (0, 0);
  2) после startNewGame = (0, 0);
  3) сумма очков двух команд после 8 взяток = 120 (listener-наблюдение
     по maxSum, т.к. notify идут без await и опрос по циклу пропускал 120);
  4) очки растут у обеих команд по ходу раунда (maxUs > 0, maxThey > 0);
  5) сброс в (0, 0) в начале нового раунда;
  6) restart сбрасывает очки в (0, 0);
  7) startNewGame сбрасывает очки в (0, 0).
- Новый round_points_pile_widget_test.dart (6):
  1) отображает 0 (число, label, Stack-кучка внутри виджета);
  2) отображает 11;
  3) отображает 60 + label «Они»;
  4) отображает 120;
  5) кучка карт — 4 рубашки (Stack.children.length == 4);
  6) 0 не скрывается.
- game_screen_test.dart дополнен: на поле 2 RoundPointsPileWidget с
  ключами round-points-us / round-points-they; points соответствуют
  getRoundPoints() (0 и 0 на старте); label «Мы»/«Они».
- Существующие 108 тестов остались зелёными.
- flutter analyze: No issues found! (0 issues).
- flutter test: 121 тест, All tests passed! (108 + 13 новых).

ПОКРЫТИЕ (flutter test --coverage + awk):
domain: 361/379 = 95.3% (24 files)
total: 1247/1385 = 90.0% (34 files)

РУЧНАЯ ПРОВЕРКА (эмулятор Medium_Phone_API_37.0, порт 5554):
- flutter run --no-resident -d emulator-5554.
- shot_14_round_points_0_0.png: старт раунда 1 — кучки «Мы» 0 и
  «Они» 0 над рукой игрока.
- shot_14_round_points_mid2.png: после первой взятки «Они» —
  «Мы» 0, «Они» 6.
- shot_14_round_points_mid3.png: «Мы» 11, «Они» 6.
- shot_14_round_points_reset.png: раунд 4, штрафы в шапке 3:3 —
  кучки очков раунда снова 0:0 (сброс на новом раунде).
- shot_14_round_points_mid5.png: раунд 4 — «Мы» 24, «Они» 14
  (рост очков по ходу раунда).
- Overflow/наложений на Medium_Phone_API_37.0 не обнаружено.

ADR:
- ADR не обновлялись: домен не менялся, правило очков взяток и
  teamPoints уже описано в ADR-0002 (очки карт Т=11, 10=10, К=4, Д=3,
  В=2; всего 120).

ОГРАНИЧЕНИЯ:
- Домен (lib/features/game/domain/**) НЕ изменялся.
- Пакеты не подключались; pubspec.yaml не менялся.
- .github/workflows/ci.yml, data-слой не менялись.
- Git-операции не выполнялись; файлы в корне не создавались;
  временное — в C:\dev\_tmp.
- Анимации кучки не делались (MVP по ТЗ).

ПРИМЕЧАНИЯ:
- Агрегация очков в контроллере — через доменный teamPoints
  (getRoundPoints читает его). Дублирования логики нет.
- В тесте «сумма 120» использован listener вместо опроса в цикле:
  _resolveTrick и _finishRound вызывают _notify() без await, поэтому
  опрос по Future.delayed(Duration.zero) мог пропустить состояние 120.
  Listener ловит каждое изменение.
- Скриншоты лежат в C:\dev\_tmp (shot_14_round_points_*.png).
