import 'package:material_ui/material_ui.dart';

class RoundPointsPileWidget extends StatelessWidget {
  const RoundPointsPileWidget({
    super.key,
    required this.points,
    required this.label,
  });

  final int points;
  final String label;

  static const double _cardWidth = 30;
  static const double _cardHeight = 42;
  static const double _stackOffset = 5;

  @override
  Widget build(BuildContext context) {
    final clamped = points < 0 ? 0 : (points > 120 ? 120 : points);
    final stack = SizedBox(
      width: _cardWidth + _stackOffset * 3,
      height: _cardHeight + _stackOffset,
      child: Stack(
        children: [
          for (var i = 0; i < 4; i++)
            Positioned(
              left: i * _stackOffset,
              top: i * _stackOffset / 2,
              child: Container(
                width: _cardWidth,
                height: _cardHeight,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade600,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.blueGrey.shade900, width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: _cardWidth - 10,
                    height: _cardHeight - 14,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                        color: Colors.blueGrey.shade200,
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        stack,
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$clamped',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
