import 'package:material_ui/material_ui.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Козёл по-восемь')),
      body: const Center(
        child: Text('Экран игры (заглушка)'),
      ),
    );
  }
}
