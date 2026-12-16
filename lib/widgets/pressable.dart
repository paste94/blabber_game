import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pulsante "tattile" da gioco da tavolo: bordo d'inchiostro e ombra netta
/// in basso. Alla pressione scende e l'ombra sparisce; al rilascio torna su.
///
/// Anche un tocco rapidissimo mostra l'intera discesa prima di risalire.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.color,
    required this.child,
    required this.onPressed,
    required this.semanticLabel,
    this.height,
    this.depth = 6,
  });

  final Color color;
  final Widget child;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double? height;

  /// Spessore dell'ombra, cioè di quanto scende il pulsante premuto.
  final double depth;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
  );
  bool _isDown = false;

  bool get _enabled => widget.onPressed != null;

  void _down() {
    _isDown = true;
    _press.forward();
  }

  void _up() {
    _isDown = false;
    if (_press.isCompleted) {
      _press.reverse();
    } else {
      // Finisce la discesa, poi risale: il tocco breve resta visibile.
      _press.forward().then((_) {
        if (mounted && !_isDown) _press.reverse();
      });
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final depth = widget.depth;
    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _down() : null,
        onTapUp: _enabled ? (_) => _up() : null,
        onTapCancel: _enabled ? _up : null,
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          opacity: _enabled ? 1 : 0.45,
          duration: AppMotion.medium,
          child: SizedBox(
            height: widget.height == null ? null : widget.height! + depth,
            child: AnimatedBuilder(
              animation: _press,
              builder: (context, child) {
                final t = AppMotion.ease.transform(_press.value);
                final drop = _enabled ? depth * t : depth;
                return Padding(
                  padding: EdgeInsets.only(top: drop, bottom: depth - drop),
                  child: DecoratedBox(
                    decoration: AppDecorations.raised(
                      color: widget.color,
                      depth: depth - drop,
                    ),
                    child: child,
                  ),
                );
              },
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
