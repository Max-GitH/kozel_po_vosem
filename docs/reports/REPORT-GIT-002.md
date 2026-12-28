[REPORT-ID]: REPORT-GIT-002
[ПО TZ]: TZ-GIT-002
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Подтверждён отзыв старого классического PAT (REPORT-GIT-001):
   - удалён в GitHub → Settings → Developer settings → Personal access tokens (classic);
   - проверен раздел Fine-grained tokens — токенов не было.
2. Проверено, что старый credential больше не работает:
   - после очистки хранилища dry-run push инициировал запрос аутентификации / отказ без интерактивности;
   - анонимное чтение публичного репозитория (ls-remote/fetch) не путается с наличием credential.
3. Очищены сохранённые credentials в Windows Credential Manager:
   - выполнено удаление записей git:https://github.com и git:https://Max-GitH@github.com (cmdkey /delete).
   - промежуточный fine-grained токен (kozel_po_vosem_fine), случайно выведенный в поле "Пользователь" при cmdkey /list, немедленно отозван; записи повторно очищены.
4. Создан новый fine-grained PAT (kozel_po_vosem_v2) с минимальными правами:
   - Repository access: Only select repositories → Max-GitH/kozel_po_vosem;
   - Permissions: Contents — Read and write; Workflows — Read and write; Metadata — Read-only;
   - ограничен срок действия; значение токена в чат и на скриншоты не передавалось.
5. Новый токен введён скрыто через интерактивное окно Git Credential Manager (вкладка Token);
   в командной строке, файлах и remote URL токен не фигурировал.
6. Проверена работа нового credential:
   - git push --dry-run origin HEAD:refs/heads/auth-check → успешно (ветка на GitHub не создана);
   - git ls-remote origin → видит 8b7021a... refs/heads/main;
   - git fetch origin → успешно;
   - git status → Your branch is up to date with 'origin/main', nothing to commit, working tree clean.
7. Проверено отсутствие секретов в проекте:
   - git grep -n -i -E "ghp_|github_pat_|token|password|secret" -- . ":(exclude)pubspec.lock" → пустой вывод.
8. Настроена базовая защита ветки main:
   - создано classic branch protection rule для pattern main;
   - Force pushes запрещены (Allow force pushes — выключено);
   - Deletions запрещены (Allow deletions — выключено);
   - Require a pull request — не включено (соло-разработчик);
   - Require status checks — не включено (нет PR-процесса).

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- git credential-manager erase (для github.com) → применено
- cmdkey /delete:git:https://github.com → Учетные данные удалены успешно
- cmdkey /delete:git:https://Max-GitH@github.com → Учетные данные удалены успешно
- git push --dry-run origin HEAD:refs/heads/auth-check → To https://github.com/Max-GitH/kozel_po_vosem.git; * [new branch] HEAD -> auth-check (dry-run, изменений на GitHub нет)
- git ls-remote origin → 8b7021af4ef474247e4b721719fdf6340b7948b8 HEAD / refs/heads/main
- git fetch origin → успешно
- git status → On branch main; Your branch is up to date with 'origin/main'; nothing to commit, working tree clean
- git grep -n -i -E "ghp_|github_pat_|token|password|secret" -- . ":(exclude)pubspec.lock" → пусто

[ПРОВЕРКИ]:
- Старый PAT отозван: да.
- Хранилище Windows очищено: да.
- Новый fine-grained токен scoped только на kozel_po_vosem: да.
- Токен введён через GCM (системное окно): да.
- ls-remote / fetch работают: да.
- Секретов в репозитории/папке нет: да.
- Защита main (no force push, no deletions): включена, подтверждено скриншотом GitHub.
- Значение токена в отчёте/чате/скриншотах отсутствует: подтверждено.

[ПРОБЛЕМЫ И РИСКИ]:
1. В ходе проверки сохранённых записей команда cmdkey /list вывела значение промежуточного токена
   (kozel_po_vosem_fine) в поле "Пользователь". Инцидент локализован: токен сразу отозван,
   записи Windows Credential Manager удалены, создан и скрыто введён новый токен v2.
   Команда cmdkey /list больше не используется.
2. Рекомендация на будущее: не выполнять cmdkey /list в чатах/демонстрациях без маскирования;
   для проверки наличия credential использовать git-операции с GCM_INTERACTIVE=never.
3. Срок действия v2 ограничен; при истечении потребуется перевыпуск токена и повторный ввод через GCM.

[ПОДТВЕРЖДЕНИЕ]:
- старый PAT отозван;
- промежуточный fine-grained PAT отозван;
- новый токен в чат, командную строку и файлы не передавался; введён скрыто через GCM;
- в отчёте нет значений токенов и нет скриншотов с токенами.

[СЛЕДУЮЩИЙ ШАГ]:
Передать REPORT-GIT-002 Архитектору. Продолжать работу в штатном режиме:
новые коммиты и push через настроенный GCM (fine-grained токен kozel_po_vosem_v2),
без публикации секретов в чат/логи. При необходимости — настройка CI status check
после появления PR-процесса.
