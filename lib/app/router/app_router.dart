import 'package:material_ui/material_ui.dart';

import '../../features/game/presentation/screens/game_screen.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
      case '/game':
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const GameScreen(),
          settings: settings,
        );
    }
  }
}
