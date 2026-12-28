[REPORT-ID]: REPORT-GIT-007
[ПО TZ]: TZ-GIT-007
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Проверена рабочая копия (git status --short --untracked-files=all):
   изменения только из TZ-DEV-006; посторонних файлов в корне нет.
2. Подтверждено, что pubspec.yaml НЕ изменён:
   git diff --quiet -- pubspec.yaml → "pubspec.yaml: NOT modified".
3. Проверено отсутствие секретов:
   - git grep по отслеживаемым файлам → совпадения только по локальной переменной _token
     в game_controller.dart (ложное срабатывание, не секрет);
   - git grep --cached по staged-файлам (без game_controller.dart) → пусто.
4. Созданы 2 коммита по Conventional Commits:
   - 43bb2623f6140efb00b95edf82408555bc69ca13:
     feat(presentation): add penalty sixes score widget
     (6 files changed, 481 insertions(+), 58 deletions(-));
     код и тесты DEV-006 — одним коммитом (правило REPORT-GIT-004).
   - da1277d18612c6b95b81fbe3cfd4d394c1bcf228:
     docs(adr): add ADR-0006 score sixes
     (1 file changed, 42 insertions(+)).
5. Выполнен push: git push origin main → 6c3f1f6..da1277d main -> main.
6. Проверен CI: workflow ci.yml, запуск CI #6 на коммите da1277d — Success (зелёный).
7. Подтверждено, что coverage/, build/, *.apk, .env, pubspec и мусор в коммиты не попали.

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- cd /c/dev/kozel_po_vosem && git status --short --untracked-files=all
  → M lib/features/game/presentation/controllers/game_controller.dart;
    M lib/features/game/presentation/screens/game_screen.dart;
    M lib/features/game/presentation/widgets/score_bar_widget.dart;
    ?? docs/adr/0006-score-sixes.md;
    ?? lib/features/game/presentation/widgets/penalty_sixes_widget.dart;
    ?? test/features/game/presentation/controllers/team_suits_test.dart;
    ?? test/features/game/presentation/widgets/penalty_sixes_widget_test.dart.
- git diff --quiet -- pubspec.yaml → pubspec.yaml: NOT modified.
- git grep ... → совпадения по _token в game_controller.dart (не секрет).
- git add (6 файлов кода и тестов) → staged; docs/adr/0006-score-sixes.md остался untracked.
- git grep --cached ... → пусто.
- git commit -m "feat(presentation): add penalty sixes score widget"
  → [main 43bb262] 6 files changed, 481 insertions(+), 58 deletions(-)
- git add docs/adr/0006-score-sixes.md;
  git commit -m "docs(adr): add ADR-0006 score sixes"
  → [main da1277d] 1 file changed, 42 insertions(+)
- git status → ahead of 'origin/main' by 2 commits, working tree clean.
- git log --oneline -4 → da1277d, 43bb262, 6c3f1f6 (origin/main), ccea6d8.
- git push origin main → 6c3f1f6..da1277d main -> main.
- git show --stat 43bb262 / da1277d → статистика подтверждена.
- git show --name-only ... | grep -i -E "coverage|build/|\.apk|\.env|pubspec" → пусто.

[ПРОВЕРКИ / ССЫЛКИ]:
- Коммиты:
  1. 43bb2623f6140efb00b95edf82408555bc69ca13 —
     feat(presentation): add penalty sixes score widget
     (6 files changed, 481 insertions(+), 58 deletions(-)):
     lib/features/game/presentation/controllers/game_controller.dart (+19/-?);
     lib/features/game/presentation/screens/game_screen.dart (+2);
     lib/features/game/presentation/widgets/penalty_sixes_widget.dart (+145);
     lib/features/game/presentation/widgets/score_bar_widget.dart (+166/-?);
     test/features/game/presentation/controllers/team_suits_test.dart (+102);
     test/features/game/presentation/widgets/penalty_sixes_widget_test.dart (+105).
  2. da1277d18612c6b95b81fbe3cfd4d394c1bcf228 —
     docs(adr): add ADR-0006 score sixes
     (1 file changed, 42 insertions(+)):
     docs/adr/0006-score-sixes.md.
- URL CI run (CI #6): https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51649408277
  Status: Success (зелёный), branch main, commit da1277d.
- pubspec.yaml: не изменён (подтверждено git diff и проверкой файлов коммитов).
- coverage/, build/, *.apk, .env, мусор: в коммитах отсутствуют.
- Секреты: отсутствуют (совпадения _token — ложное срабатывание).
- Ветка main: защита не менялась (no force push, no deletions).
- TZ-DEV-005: не смешивалась; коммиты DEV-005 остались в main (6c3f1f6).

[ПРОБЛЕМЫ И РИСКИ]:
1. git grep даёт совпадения по слову token (_token в game_controller.dart) — это локальная
   переменная для отмены устаревших асинхронных операций, не секрет. Учтено, не блокирует.
2. Предупреждения Git LF will be replaced by CRLF — штатное поведение Git for Windows.
3. Посторонние файлы в корне проекта не появлялись.

[АРТЕФАКТЫ]:
- Коммиты: 43bb262, da1277d
- URL репозитория: https://github.com/Max-GitH/kozel_po_vosem
- URL CI run: https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51649408277
- git show --stat: см. раздел [ПРОВЕРКИ / ССЫЛКИ].

[СЛЕДУЮЩИЙ ШАГ]:
Передать REPORT-GIT-007 Архитектору. Рабочее дерево чистое, CI зелёный,
секретов и артефактов в репозитории нет.
