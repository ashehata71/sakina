import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/theme.dart';
import 'sakina_icon.dart';

/// 64 dp app bar: leading icon button, title (22/28 · 600), optional actions.
class SakinaAppBar extends StatelessWidget {
  const SakinaAppBar({super.key, required this.title, this.subtitle, this.leading, this.actions = const [], this.height = 64});

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: leading == null ? 20 : 8, end: 8),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 8)],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TypeScale.appBar.copyWith(color: c.on), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 13, height: 18 / 13, color: c.onv)),
                ],
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// Surface card: radius 28, 1 dp outline-variant border.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.border = true,
    this.radius = Radii.lg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool border;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surf,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: c.outv) : null,
      ),
      child: child,
    );
  }
}

/// Card heading: title 17/26 · 600 with optional support line.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TypeScale.cardTitle.copyWith(color: c.on)),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(subtitle!, style: TypeScale.support.copyWith(color: c.onv)),
            ),
        ],
      ),
    );
  }
}

/// List row: optional leading icon, title + support, trailing widget.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.divider = false,
    this.iconColor,
  });

  final String title;
  final String? subtitle;
  final SIcon? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(border: divider ? Border(top: BorderSide(color: c.outv)) : null),
        child: Row(
          children: [
            if (icon != null) ...[SakinaIcon(icon!, color: iconColor ?? c.pri), const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 24 / 16, color: c.on)),
                  if (subtitle != null) Text(subtitle!, style: TypeScale.support.copyWith(color: c.onv)),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class NavItem {
  const NavItem(this.icon, this.label);
  final SIcon icon;
  final String label;
}

/// M3 navigation bar: 80 dp, 64 × 32 indicator pill.
class SakinaNavBar extends StatelessWidget {
  const SakinaNavBar({super.key, required this.items, required this.index, required this.onTap});

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: 80 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(color: c.sc, border: Border(top: BorderSide(color: c.outv))),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                label: items[i].label,
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 64,
                          height: 32,
                          decoration: BoxDecoration(
                            color: i == index ? c.pric : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(child: SakinaIcon(items[i].icon, color: i == index ? c.onPric : c.onv, strokeWidth: 1.9)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].label,
                          style: TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                            color: i == index ? c.on : c.onv,
                          ),
                        ),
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

/// Bottom sheet chrome: radius 28 top corners, 36 × 4 handle.
Future<T?> showSakinaSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  final c = context.colors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.surf,
    barrierColor: Colors.black.withValues(alpha: c.isDark ? .5 : .32),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg))),
    builder: (ctx) => Theme(
      data: Theme.of(context),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 28 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: c.out, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Builder(builder: builder),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Round icon tile (44 dp, radius 14) used at the start of cards.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.background, required this.foreground, this.size = 44, this.radius = 14, this.strokeWidth = 1.8});
  final SIcon icon;
  final Color background;
  final Color foreground;
  final double size;
  final double radius;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius)),
      child: Center(child: SakinaIcon(icon, size: size * .54, color: foreground, strokeWidth: strokeWidth)),
    );
  }
}
