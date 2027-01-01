import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/suit.dart';
import 'card_widget.dart';

/// Две мини-карты «шестёрок» для команды.
///
/// [stacked] == false — две карты в ряд (компактный/тестовый режим):
///   карта 1 (suit1) — min(P, 6), карта 2 (suit2) — max(P - 6, 0).
///
/// [stacked] == true — «физическая» стопка на поле:
///   P = 0: только передняя карта рубашкой вверх, нижняя скрыта;
///   P = 1..5: передняя рубашкой вверх приоткрывает нижнюю с P значками;
///   P = 6: передняя переворачивается лицом (6 значков) и полностью
///          закрывает нижнюю;
///   P = 7..12: передняя лицом (6 значков) приоткрывает нижнюю с P-6 значками;
///   P > 12: клэмп до 12.
class PenaltySixesWidget extends StatelessWidget {
  const PenaltySixesWidget({
    super.key,
    required this.penalty,
    required this.suit1,
    required this.suit2,
    this.cardWidth = 22,
    this.cardHeight = 32,
    this.stacked = false,
    this.stackOffset = 8,
    this.label,
  });

  final int penalty;
  final Suit suit1;
  final Suit suit2;
  final double cardWidth;
  final double cardHeight;
  final bool stacked;
  final double stackOffset;
  final String? label;

  int get _clamped => penalty < 0 ? 0 : (penalty > 12 ? 12 : penalty);

  // Row mode (старая формула).
  int get _rowCard1Bright => _clamped > 6 ? 6 : _clamped;
  int get _rowCard2Bright => _clamped > 6 ? _clamped - 6 : 0;

  // Stack mode (физическая модель).
  bool get _topFaceUp => _clamped >= 6;
  int get _topBright => _topFaceUp ? 6 : 0;

  bool get _bottomVisible => _clamped > 0 && _clamped != 6;
  int get _bottomBright {
    if (!_bottomVisible) return 0;
    return _clamped < 6 ? _clamped : _clamped - 6;
  }

  Widget _buildRow() {
    final front = _MiniSixCard(
      key: const ValueKey('penalty-sixes-card-0'),
      suit: suit1,
      brightCount: _rowCard1Bright,
      width: cardWidth,
      height: cardHeight,
      faceUp: true,
      highlightSixMarker: penalty >= 6,
    );
    final back = _MiniSixCard(
      key: const ValueKey('penalty-sixes-card-1'),
      suit: suit2,
      brightCount: _rowCard2Bright,
      width: cardWidth,
      height: cardHeight,
      faceUp: true,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        front,
        const SizedBox(width: 3),
        back,
      ],
    );
  }

  static const double _cardPad = 1;

  double get _rowHeight => (cardHeight - 2 * _cardPad) / 3;

  int get _visibleBottomRows {
    if (!_bottomVisible) return 0;
    return (_bottomBright + 1) ~/ 2;
  }

  double get _revealHeight {
    final rows = _visibleBottomRows;
    if (rows == 0) return 0;
    return _cardPad + rows * _rowHeight;
  }

  /// Ярких значков, реально видимых на стопке: нижняя карта приоткрыта
  /// ровно настолько, чтобы все её яркие значки были видны.
  int get visibleBrightPips => _topBright + (_bottomVisible ? _bottomBright : 0);

  Widget _buildStack() {
    final top = _MiniSixCard(
      key: const ValueKey('penalty-sixes-top'),
      suit: suit1,
      brightCount: _topBright,
      width: cardWidth,
      height: cardHeight,
      faceUp: _topFaceUp,
      highlightSixMarker: _clamped >= 6,
    );
    final bottom = _MiniSixCard(
      key: const ValueKey('penalty-sixes-bottom'),
      suit: suit2,
      brightCount: _bottomBright,
      width: cardWidth,
      height: cardHeight,
      faceUp: true,
    );

    final reveal = _revealHeight;

    return SizedBox(
      width: cardWidth,
      height: cardHeight + reveal,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_bottomVisible) Positioned(left: 0, top: 0, child: bottom),
          Positioned(left: 0, top: reveal, child: top),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = stacked ? _buildStack() : _buildRow();

    if (label == null) return cards;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        cards,
        const SizedBox(height: 2),
        Text(
          label!,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

/// Один значок масти на мини-карте: яркий или приглушённый.
class PenaltyPip extends StatelessWidget {
  const PenaltyPip({
    super.key,
    required this.suit,
    required this.bright,
  });

  final Suit suit;
  final bool bright;

  Color get color {
    final base = suit.isRed ? Colors.red.shade700 : Colors.black87;
    return bright ? base : base.withValues(alpha: 0.18);
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      suit.symbol,
      style: TextStyle(
        color: color,
        fontSize: 7,
        fontWeight: FontWeight.bold,
        height: 1,
      ),
    );
  }
}

class _MiniSixCard extends StatelessWidget {
  const _MiniSixCard({
    super.key,
    required this.suit,
    required this.brightCount,
    required this.width,
    required this.height,
    this.faceUp = true,
    this.highlightSixMarker = false,
  });

  final Suit suit;
  final int brightCount;
  final double width;
  final double height;
  final bool faceUp;
  final bool highlightSixMarker;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        highlightSixMarker ? Colors.amber.shade700 : Colors.black26;
    final borderWidth = highlightSixMarker ? 1.6 : 1.0;

    if (!faceUp) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade600,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor, width: borderWidth),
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
            width: width * 0.55,
            height: height * 0.55,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: Colors.white54),
            ),
          ),
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var row = 0; row < 3; row++)
            Expanded(
              child: Row(
                children: [
                  for (var col = 0; col < 2; col++)
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: PenaltyPip(
                            suit: suit,
                            bright: (row * 2 + col) < brightCount,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
