import 'package:material_ui/material_ui.dart' hide Card;

import '../../domain/entities/card.dart';
import '../../domain/entities/suit.dart';
import 'card_widget.dart';

/// Рука игрока (seat 0): горизонтальный скролл, подсветка валидных карт,
/// автоскролл к первой валидной карте и индикаторы «валидные за краем».
class HandWidget extends StatefulWidget {
  const HandWidget({
    super.key,
    required this.cards,
    required this.isPlayable,
    required this.onCardTap,
    this.enabled = true,
    this.selectedCard,
    this.sort = true,
    this.cardWidth = 68,
    this.cardHeight = 102,
    this.spacing = 6,
    this.trumpSuit,
    this.autoScrollDuration = const Duration(milliseconds: 250),
  });

  final List<Card> cards;
  final bool Function(Card card) isPlayable;
  final void Function(Card card) onCardTap;
  final bool enabled;
  final Card? selectedCard;
  final bool sort;
  final double cardWidth;
  final double cardHeight;
  final double spacing;
  final Suit? trumpSuit;
  final Duration autoScrollDuration;

  @override
  State<HandWidget> createState() => _HandWidgetState();
}

class _HandWidgetState extends State<HandWidget> {
  static const double _hPadding = 4;
  static const double _edgeMargin = 8;

  final ScrollController _scrollController = ScrollController();
  bool _userScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
      if (widget.enabled) _autoScroll();
    });
  }

  @override
  void didUpdateWidget(covariant HandWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldOrdered = _sortFor(oldWidget.sort, oldWidget.cards);
    final newOrdered = _sortFor(widget.sort, widget.cards);

    if (!_sameCards(oldOrdered, newOrdered)) {
      _userScrolled = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      });
      return;
    }

    final oldValid = oldOrdered.where(oldWidget.isPlayable).toSet();
    final newValid = newOrdered.where(widget.isPlayable).toSet();
    final validChanged = !_sameSet(oldValid, newValid);
    final turnStarted = !oldWidget.enabled && widget.enabled;

    if (turnStarted || (validChanged && widget.enabled)) {
      _userScrolled = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _autoScroll();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (mounted) setState(() {});
  }

  bool _sameCards(List<Card> a, List<Card> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _sameSet(Set<Card> a, Set<Card> b) {
    if (a.length != b.length) return false;
    return a.every(b.contains);
  }

  List<Card> _sortFor(bool sort, List<Card> input) {
    if (!sort) return input;
    final trump = widget.trumpSuit;
    final list = List<Card>.from(input);
    list.sort((a, b) {
      final aTrump = trump != null && a.isTrump(trump);
      final bTrump = trump != null && b.isTrump(trump);
      if (aTrump != bTrump) return aTrump ? 1 : -1;
      if (aTrump && bTrump) {
        final aJ = a.isJack;
        final bJ = b.isJack;
        if (aJ != bJ) return aJ ? 1 : -1;
        if (aJ && bJ) return a.suit.jackPriority.compareTo(b.suit.jackPriority);
        return a.rank.suitStrength.compareTo(b.rank.suitStrength);
      }
      final s = _suitOrder(a.suit).compareTo(_suitOrder(b.suit));
      if (s != 0) return s;
      return a.rank.suitStrength.compareTo(b.rank.suitStrength);
    });
    return list;
  }

  int _suitOrder(Suit s) {
    switch (s) {
      case Suit.spades:
        return 0;
      case Suit.clubs:
        return 1;
      case Suit.diamonds:
        return 2;
      case Suit.hearts:
        return 3;
    }
  }

  double _cardLeft(int index) =>
      _hPadding + index * (widget.cardWidth + widget.spacing);

  void _animateTo(double target) {
    if (!_scrollController.hasClients) return;
    _scrollController
        .animateTo(
          target,
          duration: widget.autoScrollDuration,
          curve: Curves.easeInOut,
        )
        .whenComplete(() {
      if (mounted) setState(() {});
    });
  }

  void _autoScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    if (_userScrolled) return;
    final ordered = _sortFor(widget.sort, widget.cards);
    if (ordered.isEmpty) return;

    final validIdx = <int>[
      for (var i = 0; i < ordered.length; i++)
        if (widget.isPlayable(ordered[i])) i,
    ];
    if (validIdx.isEmpty) return;

    final position = _scrollController.position;
    final viewport = position.viewportDimension;
    final offset = position.pixels;

    if (validIdx.length == ordered.length) {
      // Все карты валидны (leadSuit == null): скролл к началу руки.
      if (offset > 0) _animateTo(0);
      return;
    }

    final first = validIdx.first;
    final left = _cardLeft(first);
    final right = left + widget.cardWidth;
    if (left >= offset && right <= offset + viewport) return;

    final target = (left - _edgeMargin)
        .clamp(0.0, position.maxScrollExtent)
        .toDouble();
    _animateTo(target);
  }

  void _scrollToHiddenValid(int direction) {
    if (!_scrollController.hasClients) return;
    final ordered = _sortFor(widget.sort, widget.cards);
    final position = _scrollController.position;
    final viewport = position.viewportDimension;
    final offset = position.pixels;
    final validIdx = <int>[
      for (var i = 0; i < ordered.length; i++)
        if (widget.isPlayable(ordered[i])) i,
    ];
    if (validIdx.isEmpty) return;

    int? found;
    if (direction > 0) {
      for (final i in validIdx) {
        final right = _cardLeft(i) + widget.cardWidth;
        if (right > offset + viewport + 0.5) {
          found = i;
          break;
        }
      }
      found ??= validIdx.last;
    } else {
      for (final i in validIdx.reversed) {
        if (_cardLeft(i) < offset - 0.5) {
          found = i;
          break;
        }
      }
      found ??= validIdx.first;
    }

    final target = (_cardLeft(found) - _edgeMargin)
        .clamp(0.0, position.maxScrollExtent)
        .toDouble();
    _userScrolled = true;
    _animateTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final ordered = _sortFor(widget.sort, widget.cards);

    if (ordered.isEmpty) {
      return const SizedBox(
        height: 102,
        child: Center(
          child: Text(
            'Карт нет',
            style: TextStyle(color: Colors.black45),
          ),
        ),
      );
    }

    final validFlags = [for (final c in ordered) widget.isPlayable(c)];

    var hiddenLeft = 0;
    var hiddenRight = 0;
    if (_scrollController.hasClients) {
      final position = _scrollController.position;
      final offset = position.pixels;
      final viewport = position.viewportDimension;
      for (var i = 0; i < ordered.length; i++) {
        if (!validFlags[i]) continue;
        final left = _cardLeft(i);
        final right = left + widget.cardWidth;
        if (left < offset - 0.5) hiddenLeft++;
        if (right > offset + viewport + 0.5) hiddenRight++;
      }
    }

    return SizedBox(
      height: widget.cardHeight + 12,
      child: Stack(
        children: [
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification &&
                    notification.dragDetails != null) {
                  _userScrolled = true;
                }
                return false;
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: _hPadding,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < ordered.length; i++) ...[
                      if (i > 0) SizedBox(width: widget.spacing),
                      Builder(
                        builder: (context) {
                          final card = ordered[i];
                          final valid = validFlags[i];
                          final selected = widget.selectedCard == card;
                          return CardWidget(
                            card: card,
                            faceUp: true,
                            isValid: valid || !widget.enabled,
                            selected: selected,
                            width: widget.cardWidth,
                            height: widget.cardHeight,
                            onTap: widget.enabled && valid
                                ? () => widget.onCardTap(card)
                                : null,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (hiddenLeft > 0 && widget.enabled)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _EdgeIndicator(
                key: const ValueKey('hand-valid-indicator-left'),
                icon: Icons.chevron_left,
                count: hiddenLeft,
                onTap: () => _scrollToHiddenValid(-1),
              ),
            ),
          if (hiddenRight > 0 && widget.enabled)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: _EdgeIndicator(
                key: const ValueKey('hand-valid-indicator-right'),
                icon: Icons.chevron_right,
                count: hiddenRight,
                onTap: () => _scrollToHiddenValid(1),
              ),
            ),
        ],
      ),
    );
  }
}

class _EdgeIndicator extends StatelessWidget {
  const _EdgeIndicator({
    super.key,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 26,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.amber),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
