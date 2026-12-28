# Отчёты проекта «Козёл по-восемь»

Постоянный архив отчётов исполнителей (DEV / GIT / QA / PC) по ТЗ проекта.

## Правила именования

- Формат: `REPORT-<ROLE>-<NNN>.md`, где `<ROLE>` = `DEV` | `GIT` | `QA` | `PC`.
- `<NNN>` — трёхзначный номер по порядку (например, `REPORT-GIT-006.md`).
- `PC` — Project Configuration (настройка окружения; артефакт эпохи TZ-PC-001).
- Исключение: допускаются буквенные суффиксы у номера (`REPORT-DEV-002A.md`, `REPORT-DEV-003A.md`) — это отдельные отчёты-продолжения.
- Один отчёт = один файл. Содержимое — как прислано исполнителем; допускается лёгкое markdown-форматирование без правки смысла.

## Git-отчёты

Для git-ТЗ (`TZ-GIT-NNN`) отдельный файл `REPORT-GIT-NNN.md` не обязателен:
отчёт — это история коммитов и строка в индексе ниже.

Обязательно:
- строка в индексе: ID | TZ | DONE | дата | хеш(ы) коммитов | CI (URL/run#);
- для коммитов, меняющих код/тесты, — URL CI-прогона в индексе;
- для docs-only коммитов CI-подтверждение не требуется;
- отклонения от ТЗ — короткой пометкой в индексе или отдельным REPORT-GIT-NNN.md (по запросу Архитектора/PO).

Файл `REPORT-GIT-NNN.md` создаётся только по отдельному запросу Архитектора/PO (отклонения, инцидент, расследование).

## Индекс отчётов

| ID | TZ | Статус | Дата | Коммит(ы) в main |
|---|---|---|---|---|
| REPORT-DEV-001 | TZ-DEV-001 | DONE | 2026-12-28 | e36a59c |
| REPORT-DEV-002 | TZ-DEV-002 | DONE | 2026-12-28 | e36a59c |
| REPORT-DEV-002A | TZ-DEV-002A | DONE | 2026-12-28 | e36a59c |
| REPORT-DEV-003 | TZ-DEV-003 | DONE | 2026-12-28 | e36a59c |
| REPORT-DEV-003A | TZ-DEV-003A | DONE | 2026-12-26 | ebc9ddc |
| REPORT-DEV-004 | TZ-DEV-004 | DONE | 2026-12-26 | ebc9ddc |
| REPORT-DEV-005 | TZ-DEV-005 | DONE | 2026-12-28 | e36a59c |
| REPORT-DEV-006 | TZ-DEV-006 | DONE | 2026-12-28 | e36a59c |
| REPORT-DEV-007 | TZ-DEV-007 | DONE | 2026-12-26 | ebc9ddc |
| REPORT-DEV-008 | TZ-DEV-008 | DONE | 2026-12-25 | e587f8b |
| REPORT-GIT-001 | TZ-GIT-001 | DONE | 2026-12-28 | e36a59c |
| REPORT-GIT-002 | TZ-GIT-002 | DONE | 2026-12-28 | e36a59c |
| REPORT-GIT-003 | TZ-GIT-003 | DONE | 2026-12-28 | e36a59c |
| REPORT-GIT-004 | TZ-GIT-004 | DONE | 2026-12-28 | e36a59c |
| REPORT-GIT-005 | TZ-GIT-005 | DONE | 2026-12-26 | ebc9ddc |
| REPORT-GIT-006 | TZ-GIT-006 | DONE | 2026-12-24 | 71729a6, ccea6d8, 6c3f1f6 |
| REPORT-GIT-007 | TZ-GIT-007 | DONE | 2026-12-24 | 43bb262, da1277d; e36a59c |
| REPORT-GIT-008 | TZ-GIT-008 | DONE | 2026-12-24 | d91c960, 66408a5; e36a59c |
| REPORT-PC-001 | — | DONE | 2026-12-28 | e36a59c |
| REPORT-GIT-009 | TZ-GIT-009 | DONE | 2026-12-28 | 43fe459 |
| REPORT-DEV-009 | TZ-DEV-009 | DONE | 2026-12-29 | b5eb88c |
| REPORT-GIT-010 | TZ-GIT-010 | DONE | 2026-12-29 | 930ca72 |
| REPORT-GIT-011 | TZ-GIT-011 | DONE | 2026-12-29 | b5eb88c (откл.: docs одним коммитом) |

## Примечание

- Отчёты — процессный артефакт, не код. В них **не должно быть** секретов, токенов, паролей, credential-URL.
- Перед коммитом нового отчёта прогонять проверку:

  ```bash
  git grep -n -i -E "ghp_|github_pat_|token|password|secret|api_key|authorization|Bearer" -- docs/reports/
  ```

  Известное ложное срабатывание — слово `_token` в цитатах кода `game_controller.dart` (счётчик-поколение для отмены асинхронных операций, не секрет).

- Скриншоты и временные файлы в `docs/reports/` не кладём (они остаются в `C:\dev\_tmp` или отдельно по решению PO).
