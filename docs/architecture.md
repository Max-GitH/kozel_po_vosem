# Архитектура

## Слои

| Слой | Назначение | Может импортировать |
|---|---|---|
| domain | Сущности, абстракции репозиториев, use cases | — (только Dart) |
| data | Реализации репозиториев, DTO, источники данных | domain |
| presentation | UI, контроллеры, виджеты | domain (не data напрямую) |

## Структура `lib/`

```
lib/
  main.dart
  app/
    app.dart
    router/app_router.dart
    theme/app_theme.dart
  core/
    constants/game_constants.dart
    errors/failure.dart
    result/result.dart
  features/game/
    domain/
      entities/
        card.dart
        suit.dart
        rank.dart
        player.dart
        team.dart
        trick.dart
        round_state.dart
        game_state.dart
      repositories/game_repository.dart
      usecases/
        start_game.dart
        deal_cards.dart
        play_card.dart
        resolve_trick.dart
        calculate_round_score.dart
        apply_penalty.dart
    data/
      repositories/game_repository_impl.dart
    presentation/
      screens/game_screen.dart
      widgets/.gitkeep
      controllers/.gitkeep
```

## Правила
- domain **не** импортирует Flutter.
- presentation **не** содержит бизнес-логику.
- data — пока заглушка (см. `GameRepositoryImpl`).
