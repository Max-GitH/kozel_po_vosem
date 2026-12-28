[REPORT-ID]: REPORT-GIT-001
[ПО TZ]: TZ-GIT-001 + TZ-GIT-001A
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Проверено Git-окружение:
   - git version 2.55.0.windows.5
   - user.name=Max, user.email=donnorr87@gmail.com
   - Git Credential Manager 2.9.1 установлен, включён credential.helper=manager
2. Создан публичный репозиторий GitHub: Max-GitH/kozel_po_vosem (Public),
   без автогенерации README/.gitignore/LICENSE, default branch: main.
3. Локально в C:\dev\kozel_po_vosem выполнена инициализация Git:
   git init → git branch -M main → git remote add origin
   https://github.com/Max-GitH/kozel_po_vosem.git
   Проверен git status до и после git add .
   Создан первый коммит 8b7021a: "chore: initialize flutter project skeleton"
   Выполнен git push -u origin main.
4. Получен зелёный CI-run workflow ci.yml (CI #1, job test — Success).
5. По TZ-GIT-001A до первого commit/push проверена Android-сборка.

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- git --version → git version 2.55.0.windows.5
- git config --global --list → user.name=Max, user.email=donnorr87@gmail.com
- git credential-manager --version → 2.9.1
- git config --global credential.helper manager → применено
- grep -n "material_ui" pubspec.yaml → строка 33: material_ui: ^1.14.0
- flutter pub get → Got dependencies!
- flutter build apk --debug → успех: √ Built build\app\outputs\flutter-apk\app-debug.apk (286.5s)
- git init → Initialized empty Git repository
- git branch -M main → ветка main
- git remote add origin https://github.com/Max-GitH/kozel_po_vosem.git → применено
- git add . → файлы добавлены (предупреждения LF→CRLF, штатно для Windows)
- git commit -m "chore: initialize flutter project skeleton" →
  [main (root-commit) 8b7021a] 160 files changed, 5440 insertions(+)
- git push -u origin main → успешно:
  * [new branch] main -> main
  branch 'main' set up to track 'origin/main'.

[ПРОВЕРКА ANDROID-СБОРКИ]:
- pubspec.yaml material_ui: есть (строка 33: material_ui: ^1.14.0)
- flutter build apk --debug: успех (√ Built build\app\outputs\flutter-apk\app-debug.apk, 286.5s)

[ПРОВЕРКИ / ССЫЛКИ]:
- URL репозитория: https://github.com/Max-GitH/kozel_po_vosem
- Commit hash первого коммита: 8b7021a
- URL CI run: https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51349573917
- Remote / ветки:
  origin → https://github.com/Max-GitH/kozel_po_vosem.git (fetch/push)
  локальная main связана с origin/main
- Способ аутентификации: Git Credential Manager (режим Token, PAT classic со scope repo + workflow)
- README отображается, MIT license определяется GitHub.
- В репозитории нет build/, .dart_tool/, *.apk, .env, секретов и локальных путей.

[ПРОБЛЕМЫ И РИСКИ]:
1. Первый push отклонён GitHub: OAuth-токен GCM не имел scope workflow
   (требуется для .github/workflows/ci.yml). Решено очисткой credential
   helper и использованием PAT classic со scope repo + workflow.
2. PAT был показан на скриншоте в чате — необходимо удалить его в GitHub:
   Settings → Developer settings → Personal access tokens (classic) → Delete.
3. В CI есть предупреждение: Node.js 20 is deprecated (actions/checkout@v4).
   Не ошибка, CI зелёный; учесть при обновлении ci.yml в будущем.
4. Защита main: строгий require PR не включён (вариант А, отложено до решения Архитектора).
5. Предупреждения Git LF will be replaced by CRLF — штатное поведение Git for Windows.

[АРТЕФАКТЫ]:
- Репозиторий: https://github.com/Max-GitH/kozel_po_vosem
- CI run: https://github.com/Max-GitH/kozel_po_vosem/actions/runs/51349573917
- Локальная папка: C:\dev\kozel_po_vosem

[СЛЕДУЮЩИЙ ШАГ]:
Передать REPORT-GIT-001 Архитектору. Ждать следующего ТЗ (доменная модель и unit-тесты)
и/или решения по защите main. При следующем push использовать актуальный PAT (не публикуя в чат).
