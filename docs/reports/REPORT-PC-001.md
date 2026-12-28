[REPORT-ID]: REPORT-PC-001
[ПО TZ]: TZ-PC-001 (с дополнением TZ-PC-001A)
[СТАТУС]: DONE

[ЧТО СДЕЛАНО]:
1. Подготовлено окружение Windows 11 24H2 (build 26100.8973), Git 2.55.0.windows.5.
2. Установлен Flutter SDK 3.50.4 (channel stable) в C:\dev\flutter, путь C:\dev\flutter\bin добавлен в пользовательский PATH.
3. Установлена Android Studio Rabbit 3 | 2026.2.3 Patch 1.
4. Установлены компоненты Android SDK:
   - Android SDK Platform 37.0 (в процессе сборки также доустановлен Platform 36);
   - Android SDK Build-Tools 36.0.0;
   - Android SDK Platform-Tools 37.0.3;
   - Android SDK Command-line Tools (latest) v24.0;
   - Android Emulator 37.3.10.0;
   - Google Play Intel x86_64 Atom System Image API 37.0;
   - NDK (Side by side) 28.2.13676358.
5. Включён компонент Windows HypervisorPlatform (WHPX), выполнена перезагрузка Windows; проверено состояние Enabled.
6. Путь C:\Users\User\AppData\Local\Android\Sdk\platform-tools добавлен в PATH для работы adb.
7. Создан и проверен AVD: Medium_Phone_API_37.0 (Android 17 / API 37, x86_64).
8. Приняты Android SDK licenses (подтверждено flutter doctor: All Android licenses accepted).
9. Создан smoke-проект вне будущего репозитория: C:\dev\flutter_smoke_test.
10. Smoke-приложение собрано, установлено и запущено на эмуляторе emulator-5554 (отображается стандартный экран Flutter Demo Home Page со счётчиком).
11. Выполнен flutter test: 00:13 +1: All tests passed!
12. Глобальный JAVA_HOME (AxiomJDK-Pro-17-Full) не менялся; Android Studio использовала встроенный JBR (OpenJDK 25.0.4.1), конфликтов сборки не возникло. Visual Studio не устанавливалась (некритично по ТЗ). GitHub-репозиторий и игровая логика не создавались.

[КОМАНДЫ И РЕЗУЛЬТАТЫ]:
- git --version
  -> git version 2.55.0.windows.5
- flutter --version
  -> Flutter 3.50.4 • channel stable • Dart 3.14.4 • DevTools 2.61.0
- flutter doctor -v
  -> [√] Flutter 3.50.4 at C:\dev\flutter
  -> [√] Windows Version 11 24H2
  -> [√] Android toolchain (Android SDK at C:\Users\User\AppData\Local\Android\sdk, Emulator 37.3.10.0, Platform android-37.0, build-tools 36.0.0, all licenses accepted)
  -> [√] Chrome
  -> [X] Visual Studio not installed (некритично)
  -> [√] Connected device / Network resources
- Get-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform
  -> Enabled
- Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
  -> True
- adb devices
  -> emulator-5554   device
- flutter devices
  -> sdk gphone64 x86 64 (mobile) • emulator-5554 • android-x64 • Android 17 (API 37) (emulator)
- flutter emulators
  -> Medium_Phone_API_37.0 • Medium Phone API 37.0 • Generic • android
- cd C:\dev; flutter create flutter_smoke_test
  -> All done! Wrote 131 files.
- cd C:\dev\flutter_smoke_test; flutter run -d emulator-5554
  -> Built build\app\outputs\flutter-apk\app-debug.apk (181.2s), installed (633ms), app launched on emulator-5554.
- flutter test
  -> 00:13 +1: All tests passed!

[ПРОВЕРКИ / СКРИНШОТЫ]:
- Скриншот flutter doctor -v: Android toolchain [√], лицензии приняты.
- Скриншот запущенного эмулятора Medium_Phone_API_37.0 с рабочим столом Android.
- Скриншот запущенного smoke-приложения (Flutter Demo Home Page, счётчик 0, кнопка +).
- Скриншот терминала с результатом сборки/запуска и выводом flutter test (All tests passed!).

[ПРОБЛЕМЫ И РИСКИ]:
1. Ошибка adb not recognized: исправлено добавлением platform-tools в пользовательский PATH.
2. Ошибка Gradle при первичной сборке (Package ndk 28.2.13676358 not found) из-за бага cmdline-tools 24.0/sdkmanager при автоматической установке NDK: исправлено ручной установкой NDK (Side by side) 28.2.13676358 через Android Studio SDK Manager.
3. Предупреждение эмулятора о нехватке RAM (доступно 16007 MB при рекомендуемых 16384 MB): некритично, эмулятор работает штатно.
4. Предупреждение об устаревании sdkmanager CLI (переход на Android CLI): не влияет на сборку.
5. Visual Studio не установлена: некритичное предупреждение по ТЗ.

[АРТЕФАКТЫ / ПУТИ]:
- Flutter SDK: C:\dev\flutter
- Flutter / Dart: 3.50.4 (stable) / 3.14.4
- Android Studio: Rabbit 3 | 2026.2.3 Patch 1
- Android SDK: C:\Users\User\AppData\Local\Android\Sdk
- AVD: Medium_Phone_API_37.0 (Android 17 / API 37, x86_64)
- Smoke-проект: C:\dev\flutter_smoke_test
- APK: C:\dev\flutter_smoke_test\build\app\outputs\flutter-apk\app-debug.apk

[СЛЕДУЮЩИЙ ШАГ]:
Готов к следующему ТЗ: создание репозитория, каркаса Flutter-проекта и архитектурного скелета.
