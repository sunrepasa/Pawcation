import 'package:flutter/material.dart';

/// Palet neumorphism. Permukaan, bayangan terang, dan bayangan gelap harus
/// berasal dari satu warna dasar agar efek "timbul" terlihat lembut.
@immutable
class NeuPalette extends ThemeExtension<NeuPalette> {
  const NeuPalette({
    required this.base,
    required this.highlight,
    required this.shade,
    required this.insetFill,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.info,
    required this.warning,
    required this.danger,
  });

  /// Mode terang: krem hangat dengan aksen coklat kopi.
  static const light = NeuPalette(
    base: Color(0xFFEDE3D6),
    highlight: Color(0xFFFFFBF5),
    shade: Color(0xFFC9B8A3),
    insetFill: Color(0xFFE6DACB),
    text: Color(0xFF4A3426),
    textMuted: Color(0xFF8A7260),
    accent: Color(0xFF8B5A3C),
    onAccent: Color(0xFFFFF8F0),
    success: Color(0xFF5E7F3E),
    info: Color(0xFFB06F2E),
    warning: Color(0xFF9A7B1C),
    danger: Color(0xFFB0472F),
  );

  /// Mode gelap: coklat espresso dengan aksen karamel.
  static const dark = NeuPalette(
    base: Color(0xFF30251E),
    highlight: Color(0xFF3F3128),
    shade: Color(0xFF1B140F),
    insetFill: Color(0xFF2A201A),
    text: Color(0xFFF2E6D8),
    textMuted: Color(0xFFB9A491),
    accent: Color(0xFFD9A273),
    onAccent: Color(0xFF2B1D14),
    success: Color(0xFFA3C77E),
    info: Color(0xFFE6B07A),
    warning: Color(0xFFE2C46A),
    danger: Color(0xFFEE8D73),
  );

  final Color base;
  final Color highlight;
  final Color shade;
  final Color insetFill;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color info;
  final Color warning;
  final Color danger;

  @override
  NeuPalette copyWith({Color? base, Color? accent}) => NeuPalette(
        base: base ?? this.base,
        highlight: highlight,
        shade: shade,
        insetFill: insetFill,
        text: text,
        textMuted: textMuted,
        accent: accent ?? this.accent,
        onAccent: onAccent,
        success: success,
        info: info,
        warning: warning,
        danger: danger,
      );

  @override
  NeuPalette lerp(NeuPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return NeuPalette(
      base: l(base, other.base),
      highlight: l(highlight, other.highlight),
      shade: l(shade, other.shade),
      insetFill: l(insetFill, other.insetFill),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      success: l(success, other.success),
      info: l(info, other.info),
      warning: l(warning, other.warning),
      danger: l(danger, other.danger),
    );
  }
}

extension NeuContext on BuildContext {
  NeuPalette get neu =>
      Theme.of(this).extension<NeuPalette>() ?? NeuPalette.light;
}

/// Bayangan "timbul": gelap di kanan-bawah, terang di kiri-atas.
List<BoxShadow> neuShadows(NeuPalette p, {double depth = 6}) => [
      BoxShadow(
        color: p.shade,
        offset: Offset(depth, depth),
        blurRadius: depth * 2.2,
      ),
      BoxShadow(
        color: p.highlight,
        offset: Offset(-depth, -depth),
        blurRadius: depth * 2.2,
      ),
    ];

BoxDecoration neuRaised(
  NeuPalette p, {
  double radius = 20,
  double depth = 6,
  Color? color,
  bool circle = false,
}) =>
    BoxDecoration(
      color: color ?? p.base,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(radius),
      boxShadow: neuShadows(p, depth: depth),
    );

/// Menggambar bayangan ke dalam (efek "cekung") di dalam [rrect].
void paintNeuInset(
  Canvas canvas,
  RRect rrect,
  NeuPalette p, {
  double depth = 4,
  Color? fill,
}) {
  canvas.drawRRect(rrect, Paint()..color = fill ?? p.insetFill);
  canvas.save();
  canvas.clipRRect(rrect);
  final outer = rrect.outerRect.inflate(depth * 6);
  void shadow(Color color, Offset offset) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer)
      ..addRRect(rrect.shift(offset));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth),
    );
  }

  shadow(p.shade, Offset(depth * 0.8, depth * 0.8));
  shadow(p.highlight, Offset(-depth * 0.8, -depth * 0.8));
  canvas.restore();
}

class _InsetPainter extends CustomPainter {
  _InsetPainter(this.palette, this.radius, this.depth);

  final NeuPalette palette;
  final double radius;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    paintNeuInset(canvas, rrect, palette, depth: depth);
  }

  @override
  bool shouldRepaint(_InsetPainter old) =>
      old.palette != palette || old.radius != radius || old.depth != depth;
}

/// Permukaan cekung (untuk badge, foto kosong, tab terpilih).
class NeuInset extends StatelessWidget {
  const NeuInset({
    super.key,
    required this.child,
    this.radius = 16,
    this.depth = 3,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _InsetPainter(context.neu, radius, depth),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Kartu timbul. Bila [onTap] diisi, kartu "tertekan" saat disentuh.
class NeuCard extends StatefulWidget {
  const NeuCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(vertical: 8),
    this.radius = 22,
    this.depth = 6,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final double depth;

  @override
  State<NeuCard> createState() => _NeuCardState();
}

class _NeuCardState extends State<NeuCard> {
  bool _pressed = false;

  void _set(bool v) {
    if (widget.onTap != null && _pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      margin: widget.margin,
      padding: widget.padding,
      decoration: neuRaised(
        p,
        radius: widget.radius,
        depth: _pressed ? widget.depth * 0.3 : widget.depth,
      ),
      child: widget.child,
    );
    if (widget.onTap == null) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: card,
      ),
    );
  }
}

/// Tombol neumorphism. [primary] = tombol utama berwarna coklat.
class NeuButton extends StatefulWidget {
  const NeuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.danger = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool danger;
  final bool expand;
  final bool compact;

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton> {
  bool _pressed = false;

  void _set(bool v) {
    if (widget.onPressed != null && _pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    final enabled = widget.onPressed != null;
    final Color fg;
    final Color? bg;
    if (!enabled) {
      fg = p.textMuted.withValues(alpha: 0.6);
      bg = null;
    } else if (widget.primary) {
      fg = p.onAccent;
      bg = p.accent;
    } else {
      fg = widget.danger ? p.danger : p.accent;
      bg = null;
    }
    final depth =
        !enabled ? 1.5 : (_pressed ? 1.5 : (widget.compact ? 4.0 : 5.0));
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: fg, size: widget.compact ? 18 : 20),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w600,
              fontSize: widget.compact ? 13 : 15,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 14 : 20,
            vertical: widget.compact ? 10 : 15,
          ),
          decoration: neuRaised(p, radius: 16, depth: depth, color: bg),
          child: content,
        ),
      ),
    );
  }
}

/// Tombol ikon bulat.
class NeuIconButton extends StatefulWidget {
  const NeuIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 42,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final Color? color;

  @override
  State<NeuIconButton> createState() => _NeuIconButtonState();
}

class _NeuIconButtonState extends State<NeuIconButton> {
  bool _pressed = false;

  void _set(bool v) {
    if (widget.onPressed != null && _pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    final enabled = widget.onPressed != null;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: GestureDetector(
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: widget.size,
            height: widget.size,
            decoration: neuRaised(
              p,
              circle: true,
              depth: _pressed || !enabled ? 1.5 : 4,
            ),
            child: Icon(
              widget.icon,
              size: widget.size * 0.48,
              color: enabled
                  ? (widget.color ?? p.accent)
                  : p.textMuted.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lingkaran ikon timbul (pengganti CircleAvatar).
class NeuIconCircle extends StatelessWidget {
  const NeuIconCircle({super.key, required this.icon, this.size = 46});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    return Container(
      width: size,
      height: size,
      decoration: neuRaised(p, circle: true, depth: 3),
      child: Icon(icon, color: p.accent, size: size * 0.5),
    );
  }
}

class NeuNavItem {
  const NeuNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Navigasi bawah: tab terpilih tampil cekung.
class NeuBottomNav extends StatelessWidget {
  const NeuBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });

  final List<NeuNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.all(8),
      decoration: neuRaised(p, radius: 26, depth: 6),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: items[i].label,
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: _NavCell(item: items[i], selected: i == index),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavCell extends StatelessWidget {
  const _NavCell({required this.item, required this.selected});

  final NeuNavItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    final color = selected ? p.accent : p.textMuted;
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(item.icon, color: color),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: TextStyle(
              fontSize: 11.5,
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
    if (!selected) return content;
    return NeuInset(radius: 18, depth: 3, child: content);
  }
}

/// Garis tepi kolom input yang tampil cekung (dipasang lewat tema).
class NeuInputBorder extends InputBorder {
  const NeuInputBorder({
    required this.palette,
    this.radius = 16,
    this.outline,
    super.borderSide = BorderSide.none,
  });

  final NeuPalette palette;
  final double radius;

  /// Warna garis (mis. coklat saat fokus, merah saat error).
  final Color? outline;

  @override
  bool get isOutline => false;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  NeuInputBorder copyWith({BorderSide? borderSide}) => NeuInputBorder(
        palette: palette,
        radius: radius,
        outline: outline,
        borderSide: borderSide ?? this.borderSide,
      );

  RRect _rrect(Rect rect) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect));

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    final rrect = _rrect(rect);
    paintNeuInset(canvas, rrect, palette, depth: 4);
    if (outline != null) {
      canvas.drawRRect(
        rrect.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = outline!,
      );
    }
  }

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is NeuInputBorder &&
      other.palette == palette &&
      other.radius == radius &&
      other.outline == outline;

  @override
  int get hashCode => Object.hash(palette, radius, outline);
}
