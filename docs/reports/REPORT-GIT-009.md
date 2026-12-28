# REPORT-GIT-009

- TZ: TZ-GIT-009
- Дата: 2026-12-28
- Статус: DONE

## Коммиты (docs-only)
- e587f8b — docs(reports): archive project reports and index
- ebc9ddc — docs(reports): add REPORT-DEV-003A/004/007, REPORT-GIT-005/006
- e36a59c — docs(reports): add DEV-001/002/002A/003/005/006, GIT-001..004/007/008, PC-001
- 4e1098c — docs(reports): update index for restored reports

## Файлы в архиве (20)
- README.md
- REPORT-DEV-001.md, REPORT-DEV-002.md, REPORT-DEV-002A.md, REPORT-DEV-003.md, REPORT-DEV-003A.md
- REPORT-DEV-004.md, REPORT-DEV-005.md, REPORT-DEV-006.md, REPORT-DEV-007.md, REPORT-DEV-008.md
- REPORT-GIT-001.md … REPORT-GIT-008.md
- REPORT-PC-001.md

## CI
- Все docs-коммиты: зелёные
- Подтверждение (последний запуск): https://github.com/Max-GitH/kozel_po_vosem/actions/runs/52239444842

## Примечания
- Восстановлены отчёты, ранее числившиеся как lost: DEV-001, DEV-002, DEV-003, GIT-001..004 (коммит e36a59c).
- Добавлены DEV-002A, DEV-003A, PC-001.
- REPORT-DEV-008 ожидает отдельного test-коммита по TZ-GIT-010 (game_controller_scenarios_test.dart не включён).
- Секрет-скан по staged перед каждым docs-коммитом: чисто (известное ложное _token в цитатах game_controller.dart — не секрет).

- Примечание: файл этого отчёта создан коммитом 43fe459 (docs(reports): add REPORT-GIT-009); самореференс хеша в тексте в момент создания невозможен.
