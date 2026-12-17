import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';

Future<int?> showTargetSheet(BuildContext context) =>
    showSakinaSheet<int>(context, builder: (_) => const _TargetSheet());

class _TargetSheet extends StatefulWidget {
  const _TargetSheet();

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  static const presets = [50, 100, 200, 500, 1000];
  late int _value = AppScope.read(context).customTarget ?? 100;
  Timer? _repeat;

  void _step(int d) {
    setState(() => _value = (_value + d).clamp(1, 9999));
    HapticFeedback.selectionClick();
  }

  void _hold(int d) {
    _repeat?.cancel();
    _repeat = Timer.periodic(const Duration(milliseconds: 90), (_) => _step(d * (_value >= 100 ? 10 : 1)));
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    Widget stepper(SIcon icon, String label, int d) => GestureDetector(
          onLongPressStart: (_) => _hold(d),
          onLongPressEnd: (_) => _repeat?.cancel(),
          child: SakinaIconButton(icon: icon, tooltip: label, size: 56, background: c.sch, onPressed: () => _step(d)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.customTarget, style: TextStyle(fontSize: 22, height: 30 / 22, fontWeight: FontWeight.w600, color: c.on)),
        const SizedBox(height: 2),
        Text(s.customTargetBody, style: TypeScale.bodySmall.copyWith(color: c.onv)),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            stepper(SIcon.minus, s.decrease, -1),
            const SizedBox(width: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 132),
              child: Text(
                s.n(_value),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 72, height: 80 / 72, fontWeight: FontWeight.w600, color: c.gold),
              ),
            ),
            const SizedBox(width: 20),
            stepper(SIcon.plus, s.increase, 1),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in presets)
              SakinaChip(label: s.n(p), selected: p == _value, height: 40, fontSize: 15, onTap: () => setState(() => _value = p)),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(color: c.sc, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              SakinaIcon(SIcon.vib, size: 22, color: c.gold),
              const SizedBox(width: 12),
              Expanded(child: Text(s.strongHapticAtTarget, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: c.on))),
              SakinaSwitch(value: app.strongHapticAtTarget, onChanged: app.setStrongHaptic, label: s.strongHapticAtTarget),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            SakinaButton(
              label: s.cancel,
              kind: ButtonKind.text,
              foreground: c.onv,
              height: 52,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SakinaButton(
                label: s.saveTarget,
                height: 52,
                fontSize: 17,
                expand: true,
                onPressed: () => Navigator.of(context).pop(_value),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
