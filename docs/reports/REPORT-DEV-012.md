[REPORT] TZ-DEV-012 — DONE
Проект: C:\dev\kozel_po_vosem
Терминал: Git Bash (MINGW64)
Дата: 2027-01-01

ЦЕЛЬ:
Строгая сортировка руки игрока: козыри всегда справа (по возрастанию
силы, самый правый — В♣), некозыри слева. Presentation-only.

ИЗМЕНЁННЫЕ ФАЙЛЫ:
- lib/features/game/presentation/widgets/hand_widget.dart
- lib/features/game/presentation/screens/game_screen.dart (прокинут trumpSuit)
- test/features/game/presentation/widgets/hand_sort_test.dart (новый)

ЧТО СДЕЛАНО:
- HandWidget: добавлен опциональный параметр Suit? trumpSuit;
- _sortFor переписан с учётом козыря:
  * группа 1 (слева): некозыри, масти ♠, ♣, ♦, ♥ (без козырной),
    внутри масти по возрастанию старшинства (7→8→9→Д→К→10→Т);
  * группа 2 (справа): козыри по возрастанию силы
    7(tr)→8(tr)→9(tr)→Д(tr)→К(tr)→10(tr)→Т(tr)→В♦→В♥→В♠→В♣;
    все валеты — в группе козырей; самый правый — В♣;
  * trumpSuit == null: все карты в группе 1 по ♠♣♦♥ (зафиксировано).
- game_screen.dart: в HandWidget прокинут trumpSuit: controller.getTrumpSuit().
- Сохранены: горизонтальный скролл, приглушение невалидных, подсветка
  валидных, автоскролл (TZ-DEV-009), индикатор «валидные за краем».

ТЕСТЫ:
- Новый файл test/features/game/presentation/widgets/hand_sort_test.dart (3):
  1) козыри справа, В♣ самый правый (trump ♠);
  2) trumpSuit == null — порядок ♠♣♦♥;
  3) все валеты в группе козырей (trump ♥).
- flutter analyze: No issues found! (0 issues).
- flutter test: 103 теста, All tests passed! (было 100 + 3).

РУЧНАЯ ПРОВЕРКА (эмулятор Medium_Phone_API_37.0):
- Приложение запущено: flutter run --no-resident -d emulator-5554.
- shot_50_sort_trumps.png: козырь ♦; в руке единственный козырь — В♥,
  он крайний справа; слева некозыри ♣ (K♣ и обрезанная ♣), затем ♥
  (8♥, 9♥, Д♥) — порядок ♠♣♦♥ соблюдён; рука подскроллена к В♥
  (автоскролл TZ-DEV-009, заход ♦, ♦ в руке нет).

ОГРАНИЧЕНИЯ:
- Домен НЕ менялся.
- Пакеты не подключались; pubspec.yaml не менялся.
- .github/workflows/ci.yml и data-слой не менялись.
- Git-операции не выполнялись; файлы в корне не создавались.

ПРИМЕЧАНИЯ:
- Для trumpSuit == null выбран вариант: все карты в группе 1 по ♠♣♦♥.
