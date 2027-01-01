[REPORT] TZ-DEV-010 — DONE
Проект: C:\dev\kozel_po_vosem
Терминал: Git Bash (MINGW64)
Дата: 2026-01-01

ЦЕЛЬ:
Превратить MVP в «можно поставить на телефон и играть»: название,
иконка, версия, release APK, README для игрока, скриншоты.
Домен и игровая логика не менялись.

ИЗМЕНЁННЫЕ / ДОБАВЛЕННЫЕ ФАЙЛЫ:
- pubspec.yaml (только description и version)
- android/app/build.gradle.kts (namespace, applicationId)
- android/app/src/main/AndroidManifest.xml (android:label)
- android/app/src/main/kotlin/com/maxgith/kozel_po_vosem/MainActivity.kt (перенос)
- удалён старый путь android/app/src/main/kotlin/com/kozelpovosem/
- android/app/src/main/res/mipmap-*/ic_launcher.png (5 PNG)
- android/app/src/main/res/mipmap-*/ic_launcher_foreground.png (5 PNG)
- android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml (adaptive icon)
- android/app/src/main/res/values/colors.xml (фон иконки)
- README.md (обновлён для игрока)
- docs/screenshots/*.png (5 скриншотов, 720px)
- docs/reports/REPORT-DEV-010.md (этот отчёт)

КОНФИГУРАЦИЯ:
- pubspec.yaml:
  description: "Козёл по-восемь — командная карточная игра 2×2 на 32 картах."
  version: 0.1.0+1
  dependencies/dev_dependencies не менялись.
- android/app/build.gradle.kts:
  namespace = "com.maxgith.kozel_po_vosem"
  applicationId = "com.maxgith.kozel_po_vosem"
- AndroidManifest.xml:
  android:label="Козёл по-восемь"
- MainActivity.kt:
  package com.maxgith.kozel_po_vosem
  путь: android/app/src/main/kotlin/com/maxgith/kozel_po_vosem/MainActivity.kt

ИКОНКА:
- Сгенерирована без подключения пакетов (PowerShell + System.Drawing):
  зелёный фон #1B5E20, белая карта с чёрной «8» и красным ромбом.
- Legacy PNG: ic_launcher.png для mdpi(48), hdpi(72), xhdpi(96),
  xxhdpi(144), xxxhdpi(192).
- Adaptive icon: mipmap-anydpi-v26/ic_launcher.xml +
  ic_launcher_foreground.png для mdpi(108)..xxxhdpi(432),
  background = @color/ic_launcher_background (#1B5E20).
- Стандартная Flutter-иконка заменена.

RELEASE APK:
- Сборка: flutter build apk --release — успешно.
- Путь: build/app/outputs/flutter-apk/app-release.apk
- Размер: 42.4 MB (Flutter-вывод), 43M на диске.
- Подпись: debug-ключом (как по умолчанию во Flutter; keystore в этом TZ
  не настраивался).
- Установка на эмулятор (emulator-5554, Android API 37):
  adb install -r ... — Success.
- dumpsys package: versionCode=1, minSdk=24, targetSdk=36;
  versionName=0.1.0 (из pubspec).
- Запуск и игра: приложение запущено, сыграно несколько ходов;
  заголовок «Козёл по-восемь», стол, карты, ход игрока, автоскролл и
  индикатор скрытых валидных работают.
- AAB (appbundle) не собирался (нужен keystore — отдельно).

ТЕСТЫ И КАЧЕСТВО:
- flutter analyze: No issues found!
- flutter test: 94 теста, All tests passed!
- Новых тестов не добавлялось (по ТЗ).
- Домен и presentation-логика не менялись.

README ДЛЯ ИГРОКА:
- Обновлён корневой README.md (118 строк).
- Разделы: О игре, Правила (кратко), Скриншоты, Как играть / управление,
  Сборка и запуск, Структура проекта, Лицензия.
- Правила человекочитаемо: 4 игрока, 2 команды 2×2, 32 карты (7..Т),
  козырь, вальты всегда козыри, очки, штрафы до 12.
- Ссылки на docs/screenshots/ и docs/adr/, docs/reports/.

СКРИНШОТЫ:
- docs/screenshots/ (ширина 720px, PNG):
  01_table_player_turn.png — стол и ход игрока (release-сборка)
  02_praise_dialog.png     — диалог хвалы
  03_trick.png             — взятка на столе
  04_field_sixes.png       — стопки шестёрок на поле
  05_game_over.png         — конец игры
- Размеры: 110–183 KB каждый.

ОГРАНИЧЕНИЯ:
- Домен (lib/features/game/domain/**) не менялся.
- Игровая логика и presentation-логика не менялись.
- Новые пакеты не подключались (flutter_launcher_icons и т.п. — нет).
- pubspec.yaml: изменены только version и description.
- .github/workflows/ci.yml и data-слой не менялись.
- Git-операции не выполнялись; файлы в корне — только README.md
  (обновление), остальное в android/, docs/, test/.

ПРИМЕЧАНИЯ:
- Во время ручной проверки ADB потерял эмулятор (device offline);
  восстановлено холодной загрузкой:
  emulator.exe -avd Medium_Phone_API_37.0 -no-snapshot-load.
- Иконка сгенерирована скриптом PowerShell (System.Drawing), без
  сторонних пакетов и без сетевых ресурсов.
