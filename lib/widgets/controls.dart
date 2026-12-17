import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';
import '../theme/motion.dart';
import 'geometry.dart';
import 'sakina_icon.dart';

enum ButtonKind { filled, gold, tonal, outlined, text }

/// Pill button, 48 dp high by default. Variants follow the components board.
class SakinaButton extends StatelessWidget {
  const SakinaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.filled,
    this.icon,
    this.trailingIcon,
    this.height = 48,
    this.expand = false,
    this.fontSize = 16,
    this.width,
    this.background,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final SIcon? icon;
  final SIcon? trailingIcon;
  final double height;
  final bool expand;
  final double fontSize;
  final double? width;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disabled = onPressed == null;
    Color? bg;
    Gradient? gradient;
    Color fg;
    BorderSide side = BorderSide.none;
    switch (kind) {
      case ButtonKind.filled:
        bg = c.pri;
        fg = c.onPri;
      case ButtonKind.gold:
        gradient = Brand.goldLeaf;
        fg = Brand.onGoldLeaf;
      case ButtonKind.tonal:
        bg = c.pric;
        fg = c.onPric;
      case ButtonKind.outlined:
        fg = c.isDark ? c.pri : c.pri;
        side = BorderSide(color: c.out, width: 1.5);
      case ButtonKind.text:
        fg = c.pri;
    }
    if (background != null) bg = background;
    if (foreground != null) fg = foreground!;
    if (disabled) {
      bg = c.sch;
      gradient = null;
      fg = c.out;
    }
    final shape = StadiumBorder(side: side);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[SakinaIcon(icon!, size: 20, color: fg, strokeWidth: 2), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, height: 1.2, color: fg),
          ),
        ),
        if (trailingIcon != null) ...[const SizedBox(width: 8), SakinaIcon(trailingIcon!, size: 20, color: fg, strokeWidth: 2)],
      ],
    );
    return SizedBox(
      height: height,
      width: expand ? double.infinity : width,
      child: Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: ShapeDecoration(shape: shape, color: bg, gradient: gradient),
          child: InkWell(
            onTap: onPressed,
            overlayColor: WidgetStatePropertyAll(fg.withValues(alpha: .12)),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: content),
          ),
        ),
      ),
    );
  }
}

/// 48 dp round icon button.
class SakinaIconButton extends StatelessWidget {
  const SakinaIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 48,
    this.iconSize = 24,
    this.background = Colors.transparent,
    this.foreground,
    this.border,
  });

  final SIcon icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final double iconSize;
  final Color background;
  final Color? foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? context.colors.on;
    return Semantics(
      button: true,
      label: tooltip,
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: background,
          shape: CircleBorder(side: border == null ? BorderSide.none : BorderSide(color: border!, width: 1.5)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(child: SakinaIcon(icon, size: iconSize, color: fg, strokeWidth: 1.9)),
          ),
        ),
      ),
    );
  }
}

/// Filter / choice chip: radius 16 (18 for 40 dp chips), check icon when selected.
class SakinaChip extends StatelessWidget {
  const SakinaChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 36,
    this.fontSize = 14,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final double fontSize;
  final SIcon? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.onPric : c.onv;
    final radius = BorderRadius.circular(height >= 40 ? 18 : 16);
    return AnimatedContainer(
      duration: Motion.short4,
      curve: Motion.standard,
      height: height,
      decoration: BoxDecoration(
        color: selected ? c.pric : Colors.transparent,
        borderRadius: radius,
        border: Border.all(color: selected ? Colors.transparent : c.out, width: 1.5),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[SakinaIcon(SIcon.check, size: 18, color: fg, strokeWidth: 2.2), const SizedBox(width: 6)]
                else if (icon != null) ...[SakinaIcon(icon!, size: 18, color: fg, strokeWidth: 2), const SizedBox(width: 6)],
                Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, color: fg, height: 1.2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SegmentOption {
  const SegmentOption(this.label, {this.trailingIcon});
  final String label;
  final SIcon? trailingIcon;
}

/// Segmented button with a check on the selected segment.
class SakinaSegmented extends StatelessWidget {
  const SakinaSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.height = 44,
    this.fontSize = 15,
  });

  final List<SegmentOption> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: height,
      decoration: BoxDecoration(
        border: Border.all(color: c.out, width: 1.5),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: i == 0 ? null : BorderDirectional(start: BorderSide(color: c.out)),
                ),
                child: Material(
                  color: i == selected ? c.pric : Colors.transparent,
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (i == selected) ...[
                          SakinaIcon(SIcon.check, size: 18, color: c.onPric, strokeWidth: 2.2),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          options[i].label,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w600,
                            color: i == selected ? c.onPric : c.onv,
                          ),
                        ),
                        if (options[i].trailingIcon != null && i != selected) ...[
                          const SizedBox(width: 6),
                          SakinaIcon(options[i].trailingIcon!, size: 16, color: c.onv),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// M3 switch: 52 × 32, thumb 24 when on, 16 when off.
class SakinaSwitch extends StatelessWidget {
  const SakinaSwitch({super.key, required this.value, required this.onChanged, this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!value);
        },
        child: SizedBox(
          width: 52,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: Motion.short4,
              curve: Motion.standard,
              width: 52,
              height: 32,
              decoration: BoxDecoration(
                color: value ? c.pri : c.sch,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: value ? c.pri : c.out, width: 2),
              ),
              child: AnimatedAlign(
                duration: Motion.short4,
                curve: Motion.standard,
                alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: AnimatedContainer(
                  duration: Motion.short4,
                  curve: Motion.standard,
                  margin: EdgeInsets.symmetric(horizontal: value ? 2 : 4),
                  width: value ? 24 : 16,
                  height: value ? 24 : 16,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: value ? c.onPri : c.out),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Track + 28 dp thumb with a ring of [ringColor]. Optional discrete steps.
class SakinaSlider extends StatelessWidget {
  const SakinaSlider({super.key, required this.value, required this.onChanged, this.steps, this.semanticLabel});

  /// 0 to 1, or a step index when [steps] is set.
  final double value;
  final ValueChanged<double> onChanged;
  final int? steps;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final frac = steps == null ? value : value / (steps! - 1);
      void update(double dx) {
        var f = (dx / w).clamp(0.0, 1.0);
        if (rtl) f = 1 - f;
        if (steps != null) {
          final s = (f * (steps! - 1)).round().toDouble();
          if (s != value) {
            HapticFeedback.selectionClick();
            onChanged(s);
          }
        } else {
          onChanged(f);
        }
      }

      return Semantics(
        slider: true,
        label: semanticLabel,
        value: steps == null ? '${(value * 100).round()}%' : '${value.round() + 1}/$steps',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => update(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => update(d.localPosition.dx),
          child: SizedBox(
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                Positioned(left: 0, right: 0, top: 16, child: _bar(c.pric, null)),
                PositionedDirectional(start: 0, top: 16, width: w * frac, child: _bar(c.pri, null)),
                if (steps != null)
                  for (var i = 0; i < steps!; i++)
                    PositionedDirectional(
                      start: (w * i / (steps! - 1) - 4).clamp(0, w - 8),
                      top: 16,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= value ? c.surf.withValues(alpha: .9) : c.out.withValues(alpha: .8),
                        ),
                      ),
                    ),
                AnimatedPositionedDirectional(
                  duration: Motion.short2,
                  start: w * frac - 14,
                  top: 6,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.pri,
                      boxShadow: [BoxShadow(color: c.surf, spreadRadius: 4), BoxShadow(color: c.shadow, blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _bar(Color color, double? width) =>
      Container(height: 8, width: width, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)));
}

/// Small rounded status label (e.g. "مفعّل", "بعد العصر").
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.height = 28,
    this.border,
  });

  final String label;
  final Color background;
  final Color foreground;
  final SIcon? icon;
  final double height;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(height / 2),
        border: border == null ? null : Border.all(color: border!, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[SakinaIcon(icon!, size: 16, color: foreground, strokeWidth: 2), const SizedBox(width: 4)],
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: foreground, height: 1.2)),
        ],
      ),
    );
  }
}

/// Overall progress: one segment per dhikr, current one partly filled and
/// filling from the start edge.
class SegmentProgress extends StatelessWidget {
  const SegmentProgress({super.key, required this.fractions, required this.fill, required this.track});

  final List<double> fractions;
  final Color fill;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < fractions.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(6)),
              clipBehavior: Clip.antiAlias,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fractions[i]),
                duration: Motion.medium2,
                curve: Motion.easeOutCubic,
                builder: (_, v, _) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: v.clamp(0, 1),
                  child: ColoredBox(color: fill),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Animated ring for counters: sweeps to [value] in 240 ms.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.size,
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
    this.child,
  });

  final double size;
  final double value;
  final Color color;
  final Color track;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: Motion.reducedOf(context) ? Duration.zero : const Duration(milliseconds: 240),
      curve: Motion.easeOutCubic,
      builder: (_, v, child) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: Motion.medium2,
        curve: Motion.easeInOut,
        builder: (_, col, _) => CustomPaint(
          size: Size.square(size),
          painter: RingPainter(value: v, track: track, color: col ?? color, stroke: stroke),
          child: SizedBox.square(dimension: size, child: child),
        ),
      ),
      child: child,
    );
  }
}

/// Onboarding page dots: current one is a 28 dp pill.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: Motion.medium2,
            curve: Motion.standard,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(color: i == index ? c.pri : c.outv, borderRadius: BorderRadius.circular(4)),
          ),
      ],
    );
  }
}
