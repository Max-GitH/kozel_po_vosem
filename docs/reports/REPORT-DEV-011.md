[REPORT] TZ-DEV-011 — DONE
Проект: C:\dev\kozel_po_vosem
Терминал: Git Bash (MINGW64)
Дата: 2027-01-01

ЦЕЛЬ:
Исправить доменное правило: валет любой масти — ВСЕГДА козырь, а не карта
своей номинальной масти. Обновить ADR-0002, доменные тесты, ботов и
UI-подсветку (через домен).

ИЗМЕНЁННЫЕ ФАЙЛЫ:
- lib/features/game/domain/services/trick_rules.dart
- lib/features/game/domain/usecases/play_card.dart
- docs/adr/0002-domain-rules.md (rev.2)
- test/features/game/domain/trick_rules_test.dart
- test/features/game/domain/game_loop_test.dart
- test/features/game/domain/jack_trump_lead_test.dart (новый)

ЧТО СДЕЛАНО В ДОМЕНЕ:
- isValidPlay (trick_rules.dart):
  * leadSuit == trumpSuit (заход козырем, в т.ч. валетом): если есть козырь —
    обязан играть козырь (любой валет или карту козырной масти); нет — сброс.
  * leadSuit != trumpSuit: если есть карта этой масти (НЕ валет) — обязан
    играть её; иначе — козырь (если есть), иначе сброс.
  * Валет не считается картой своей номинальной масти.
- play_card.dart:
  * newLeadSuit = round.leadSuit ?? (card.isTrump(trumpSuit) ? trumpSuit : card.suit);
  * заход валетом или козырной картой даёт leadSuit = trumpSuit;
    заход некозырной картой — leadSuit = её масть.
- card.dart (isTrump / beats): уже трактовали валеты как козыри и
  jackPriority (♣>♠>♥>♦) — не менялся.
- resolve_trick.dart / resolveTrick — через beats, не менялись.
- Боты и UI-подсветка используют isValidPlay — автоматически по новому
  правилу; отдельной логики масти валета у ботов нет.

ADR-0002:
- Обновлён (rev.2, пометка TZ-DEV-011): валет любой масти — всегда козырь;
  follow-suit, leadSuit, сравнение; старшинство козырей
  7<8<9<Д<К<10<Т<В♦<В♥<В♠<В♣.
- Порядок некозырных рангов (подтверждено PO): 7<8<9<Д<К<10<Т
  (Rank.suitStrength: Т>10>К>Д>9>8>7); формулировка TZ-DEV-011 с
  Т>К>Д>10 была ошибкой ТЗ. Тест suit rank order проверяет порядок.

ТЕСТЫ:
- Обновлены/добавлены доменные тесты:
  * trick_rules_test.dart: jack is never a card of its nominal suit;
    lead by jack forces trump; lead by non-trump suit: jacks of that suit
    are not following suit; jacks beat trump ace; J♦ beats A(trump) and K(trump).
  * game_loop_test.dart: тест 60:60 переписан под новую семантику
    (заход валетом = заход козырем).
  * jack_trump_lead_test.dart (новый): lead by jack -> leadSuit = trumpSuit;
    lead by trump card -> leadSuit = trumpSuit; lead by non-trump -> suit.
- flutter test: 100 тестов, All tests passed! (domain 53, presentation 47).
- flutter analyze: No issues found! (0 issues).

РУЧНАЯ ПРОВЕРКА (эмулятор Medium_Phone_API_37.0):
- Пересобрано и запущено: flutter run --no-resident -d emulator-5554.
- shot_40_jack_not_own_suit.png: козырь ♠, заход ♦ (не козырь), на столе
  9♦, 10♦, K♣; в руке В♦ приглушён (валет — козырь, не ♦), 8♦ и 7♦ яркие.
  Подтверждает, что валет не считается картой своей масти.
- Пользователь походил валетом: валет (старший козырь) забрал взятку,
  трюк разрешился мгновенно; промежуточный кадр «все играют козырь» не
  пойман (shot_41_jack_lead.png — пустой стол после разрешения).
  Правило «заход валетом → все обязаны играть козырь» подтверждено
  доменными тестами и тем, что боты используют isValidPlay.

ОГРАНИЧЕНИЯ:
- Домен изменён только по существу правила (isValidPlay, leadSuit).
- Presentation не менялся (кроме следствий от домена).
- Пакеты не подключались; pubspec.yaml не менялся.
- .github/workflows/ci.yml и data-слой не менялись.
- Git-операции не выполнялись; файлы в корне не создавались.

ПРИМЕЧАНИЯ:
- Порядок некозырных рангов: код и ADR-0002 (rev.2, п. (g)) — Т>10>К>Д>9>8>7;
  ошибка в тексте TZ-DEV-011 (Т>К>Д>10) исправлена в ADR, подтверждено PO.
