[REPORT-ID]: REPORT-GIT-003
[ПО TZ]: TZ-GIT-003
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Проверена рабочая копия (git status): обнаружены посторонние пустые untracked-файлы
   в корне проекта (1, 2, 3, diamonds, hearts, king, Бубна. и т.п., всего 25 шт.).
   Они перемещены вне репозитория в C:\dev\_kozel_trash (без безвозвратного удаления).
   После очистки в git status остались только файлы из TZ-DEV-002/002A.
2. Проверено отсутствие секретов:
   git grep -n -i -E "ghp_|github_pat_|token|password|secret" -- . ":(exclude)pubspec.lock"
   → пустой вывод.
3. Проверено, что coverage/ игнорируется: grep -n "coverage/" .gitignore → строки 34 и 58.
4. Сделаны два коммита по Conventional Commits:
   - 7064295: feat(domain): implement core game rules with unit tests (16 files, +666/-2);
   - 94414b5: docs(adr): add ADR-0002 domain rules (1 file, +18).
5. Выполнен push в main: git push origin main → 8b7021a..94414b5 main -> main.
6. Проверен CI: workflow ci.yml, запуск CI #2 на коммите 94414b5 — Success (47s, job test 39s).
7. Подтверждено, что coverage/ в коммиты не попал (git show --name-only | grep coverage — пусто).

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- cd /c/dev/kozel_po_vosem && git status → modified: .gitignore, card.dart, game_state.dart, rank.dart, suit.dart;
  untracked: docs/adr/0002-domain-rules.md, deal_result.dart, deck.dart, penalty.dart, round_result.dart,
  services/, 5 test-файлов + посторонние пустые файлы (перемещены в _kozel_trash).
- mkdir -p /c/dev/_kozel_trash && mv -v -- ... → 25 файлов перемещено.
- git grep -n -i -E "ghp_|github_pat_|token|password|secret" -- . ":(exclude)pubspec.lock" → пусто.
- grep -n "coverage/" .gitignore → 34:/coverage/, 58:coverage/
- git add .gitignore lib/features/game/domain/ test/features/game/domain/ → staged 16 файлов.
- git commit -m "feat(domain): implement core game rules with unit tests"
  → [main 7064295] 16 files changed, 666 insertions(+), 2 deletions(-)
- git add docs/adr/0002-domain-rules.md && git commit -m "docs(adr): add ADR-0002 domain rules"
  → [main 94414b5] 1 file changed, 18 insertions(+)
- git status → Your branch is ahead of 'origin/main' by 2 commits; working tree clean.
- git push origin main → 8b7021a..94414b5 main -> main.
- git show --stat 7064295 → 16 files changed, 666 insertions(+), 2 deletions(-)
- git show --stat 94414b5 → docs/adr/0002-domain-rules.md | 18 ++++++++++++++++++
- git show --name-only --pretty=format: 7064295 94414b5 | grep -i coverage → пусто.

[ПРОВЕРКИ / ССЫЛКИ]:
- Commit 1: 70642958ba6c3bf76ea0212aca5bf8809a53ffbd
  feat(domain): implement core game rules with unit tests (16 files, +666/-2)
- Commit 2: 94414b5425bf738863554e30522de2b9436eb592
  docs(adr): add ADR-0002 domain rules (1 file, +18)
- URL CI run (CI #2): https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51384963881
  Status: Success, total duration 47s, job test 39s, branch main.
- coverage/ в коммитах: отсутствует (подтверждено git show).
- build/, .dart_tool/, *.apk, .env, секреты: в коммитах отсутствуют.
- Ветка main: push успешен, ветка защищена (no force push, no deletions) — не менялась.

[ПРОБЛЕМЫ И РИСКИ]:
1. В корне проекта были обнаружены 25 посторонних пустых untracked-файлов
   (1, 2, 3, diamonds, hearts, king, nine, queen, seven, spades, ten, Бубна., Дама, Король, Пика, Черва,
   3, 4., 7., 8, 9, =, diamonds., eight и т.п.). Вероятно, артефакт отладочного вывода в DEV-чате.
   Файлы перемещены в C:\dev\_kozel_trash (вне репозитория), в коммиты не попали.
   Рекомендация DEV-чату: проверить, откуда эти файлы появились, и не создавать их в корне проекта.
2. В CI осталось информационное предупреждение Node.js 20 is deprecated (actions/checkout@v4).
   Не ошибка, CI зелёный. Учесть при обновлении ci.yml в будущем.
3. Предупреждения Git LF will be replaced by CRLF — штатное поведение Git for Windows.

[АРТЕФАКТЫ]:
- Коммиты: 7064295, 94414b5
- URL репозитория: https://github.com/Max-GitH/kozel_po_vosem
- URL CI run: https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51384963881
- Перемещённый мусор: C:\dev\_kozel_trash (25 пустых файлов, вне репозитория)

[СЛЕДУЮЩИЙ ШАГ]:
Передать REPORT-GIT-003 Архитектору. Продолжать работу в штатном режиме:
новые изменения — по Conventional Commits, через feat/fix/docs-ветки или напрямую в main
(защита от force push и удаления активна). CI зелёный, секретов и артефактов в репо нет.
