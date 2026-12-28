[REPORT-ID]: REPORT-GIT-008
[ПО TZ]: TZ-GIT-008
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Проверена рабочая копия (git status --short --untracked-files=all):
   изменения только из TZ-DEV-007; посторонних файлов в корне нет.
2. Подтверждено, что pubspec.yaml НЕ изменён:
   git diff --quiet -- pubspec.yaml → "pubspec.yaml: NOT modified".
3. Проверено отсутствие секретов:
   - git grep по отслеживаемым файлам → совпадения только по локальной переменной _token
     в game_controller.dart (известное ложное срабатывание, не секрет);
   - git grep --cached по staged-файлам (без game_controller.dart) → пусто.
4. Созданы 2 коммита по Conventional Commits:
   - d91c9602bde1058629c11d39a0b2f3bfecb69bb1:
     feat(presentation): move penalty sixes to field, tap author badge
     (7 files changed, 590 insertions(+), 160 deletions(-));
     код и тесты DEV-007 — одним коммитом (правило REPORT-GIT-004).
   - 66408a5a35039e565c3f992b4a8a9de7ac815960:
     docs(adr): update ADR-0006 for penalty sixes on field
     (1 file changed, 43 insertions(+), 12 deletions(-)).
5. Выполнен push: git push origin main → da1277d..66408a5 main -> main.
6. Проверен CI: workflow ci.yml, запуск CI #7 на коммите 66408a5 — Success (зелёный).
7. Подтверждено, что coverage/, build/, *.apk, .env, pubspec и мусор в коммиты не попали.

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- cd /c/dev/kozel_po_vosem && git status --short --untracked-files=all
  → M docs/adr/0006-score-sixes.md;
    M lib/features/game/presentation/screens/game_screen.dart;
    M lib/features/game/presentation/widgets/penalty_sixes_widget.dart;
    M lib/features/game/presentation/widgets/score_bar_widget.dart;
    M lib/features/game/presentation/widgets/trick_area_widget.dart;
    M test/features/game/presentation/widgets/game_screen_test.dart;
    ?? test/features/game/presentation/widgets/penalty_sixes_stack_test.dart;
    ?? test/features/game/presentation/widgets/trick_area_widget_test.dart.
- git diff --quiet -- pubspec.yaml → pubspec.yaml: NOT modified.
- git grep ... → совпадения по _token в game_controller.dart (не секрет).
- git add (7 файлов кода и тестов) → staged; docs/adr/0006-score-sixes.md остался не staged (M).
- git grep --cached ... (без game_controller.dart) → пусто.
- git commit -m "feat(presentation): move penalty sixes to field, tap author badge"
  → [main d91c960] 7 files changed, 590 insertions(+), 160 deletions(-)
- git add docs/adr/0006-score-sixes.md;
  git commit -m "docs(adr): update ADR-0006 for penalty sixes on field"
  → [main 66408a5] 1 file changed, 43 insertions(+), 12 deletions(-)
- git status → ahead of origin/main by 2 commits, working tree clean.
- git log --oneline -4 → 66408a5, d91c960, da1277d (origin/main), 43bb262.
- git push origin main → da1277d..66408a5 main -> main.
- git show --stat d91c960 / 66408a5 → статистика подтверждена.
- git show --name-only ... | grep -i -E "coverage|build/|\.apk|\.env|pubspec" → пусто.

[ПРОВЕРКИ / ССЫЛКИ]:
- Коммиты:
  1. d91c9602bde1058629c11d39a0b2f3bfecb69bb1 —
     feat(presentation): move penalty sixes to field, tap author badge
     (7 files changed, 590 insertions(+), 160 deletions(-)):
     lib/features/game/presentation/screens/game_screen.dart (106 +/-);
     lib/features/game/presentation/widgets/penalty_sixes_widget.dart (181 +/-);
     lib/features/game/presentation/widgets/score_bar_widget.dart (48 +/-);
     lib/features/game/presentation/widgets/trick_area_widget.dart (171 +/-);
     test/features/game/presentation/widgets/game_screen_test.dart (32 +/-);
     test/features/game/presentation/widgets/penalty_sixes_stack_test.dart (+99);
     test/features/game/presentation/widgets/trick_area_widget_test.dart (+113).
  2. 66408a5a35039e565c3f992b4a8a9de7ac815960 —
     docs(adr): update ADR-0006 for penalty sixes on field
     (1 file changed, 43 insertions(+), 12 deletions(-)):
     docs/adr/0006-score-sixes.md.
- URL CI run (CI #7): https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51655975336
  Status: Success (зелёный), branch main, commit 66408a5.
- pubspec.yaml: не изменён (подтверждено git diff и проверкой файлов коммитов).
- coverage/, build/, *.apk, .env, мусор: в коммитах отсутствуют.
- Секреты: отсутствуют (совпадения _token — ложное срабатывание).
- Ветка main: защита не менялась (no force push, no deletions).
- TZ-DEV-006: не смешивалась; коммиты DEV-006 остались в main (da1277d).

[ПРОБЛЕМЫ И РИСКИ]:
1. git grep даёт совпадения по слову token (_token в game_controller.dart) — это локальная
   переменная для отмены устаревших асинхронных операций, не секрет. Учтено, не блокирует.
2. Предупреждения Git LF will be replaced by CRLF — штатное поведение Git for Windows.
3. Посторонние файлы в корне проекта не появлялись.

[АРТЕФАКТЫ]:
- Коммиты: d91c960, 66408a5
- URL репозитория: https://github.com/Max-GitH/kozel_po_vosem
- URL CI run: https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51655975336
- git show --stat: см. раздел [ПРОВЕРКИ / ССЫЛКИ].

[СЛЕДУЮЩИЙ ШАГ]:
Передать REPORT-GIT-008 Архитектору. Рабочее дерево чистое, CI зелёный,
секретов и артефактов в репозитории нет.
