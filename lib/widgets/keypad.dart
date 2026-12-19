import 'package:flutter/material.dart';

import '../core/format.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

const kDeleteKey = 'del';

/// Numeric keypad. Keys fire on touch-down so fast typing feels immediate.
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.onKey,
    this.decimal = false,
    this.enabled = true,
    this.keyHeight = 60,
    this.gap = 10,
  });

  final ValueChanged<String> onKey;
  final bool decimal;
  final bool enabled;
  final double keyHeight;
  final double gap;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    [',', '0', kDeleteKey],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < _rows.length; r++)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : gap),
            child: Row(
              children: [
                for (var c = 0; c < 3; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  Expanded(
                    child: _Key(
                      value: _rows[r][c],
                      height: keyHeight,
                      enabled: enabled && (_rows[r][c] != ',' || decimal),
                      hidden: _rows[r][c] == ',' && !decimal,
                      onKey: onKey,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Key extends StatefulWidget {
  const _Key({
    required this.value,
    required this.height,
    required this.enabled,
    required this.hidden,
    required this.onKey,
  });

  final String value;
  final double height;
  final bool enabled;
  final bool hidden;
  final ValueChanged<String> onKey;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (widget.hidden) return SizedBox(height: widget.height);
    final isDelete = widget.value == kDeleteKey;
    final label = isDelete ? context.l10n.deleteKey : (widget.value == ',' ? context.l10n.decimalKey : widget.value);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled
            ? (_) {
                setState(() => _down = true);
                widget.onKey(widget.value);
              }
            : null,
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedContainer(
          duration: Duration(milliseconds: _down ? 40 : 160),
          curve: Curves.easeOut,
          height: widget.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _down ? p.border : (isDelete ? p.border.withValues(alpha: 0) : p.surfaceAlt),
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedScale(
            scale: _down ? 0.92 : 1,
            duration: const Duration(milliseconds: 120),
            child: isDelete
                ? Icon(Icons.backspace_outlined, size: 22, color: p.textMuted)
                : Text(
                    // The decimal key sends ',' and shows the separator of the language.
                    widget.value == ',' ? kDecimal : widget.value,
                    style: Txt.number(
                      context,
                      widget.value == ',' ? 28 : 25,
                      weight: FontWeight.w500,
                      color: widget.enabled ? p.text : p.textFaint,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
