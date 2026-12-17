import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/layout.dart';

/// Wheel picker for the reminder interval: a number column and a unit column
/// over a tonal selection pill.
Future<int?> showIntervalPicker(BuildContext context, int minutes) =>
    showSakinaSheet<int>(context, builder: (_) => _IntervalPicker(initial: minutes));

class _IntervalPicker extends StatefulWidget {
  const _IntervalPicker({required this.initial});
  final int initial;

  @override
  State<_IntervalPicker> createState() => _IntervalPickerState();
}

class _IntervalPickerState extends State<_IntervalPicker> {
  static const minuteValues = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55];
  static const hourValues = [1, 2, 3, 4, 5, 6];
  static const extent = 52.0;

  late bool _hours = widget.initial >= 60 && widget.initial % 60 == 0;
  late int _value = _hours ? widget.initial ~/ 60 : widget.initial;
  late final _numbers = FixedExtentScrollController(initialItem: _values.indexOf(_value).clamp(0, _values.length - 1));
  late final _units = FixedExtentScrollController(initialItem: _hours ? 1 : 0);

  List<int> get _values => _hours ? hourValues : minuteValues;
  int get _minutes => _hours ? _value * 60 : _value;

  @override
  void dispose() {
    _numbers.dispose();
    _units.dispose();
    super.dispose();
  }

  Widget _wheel({required FixedExtentScrollController controller, required List<String> labels, required ValueChanged<int> onSelected}) {
    final c = context.colors;
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: extent,
      diameterRatio: 3,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (i) {
        HapticFeedback.selectionClick();
        onSelected(i);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: labels.length,
        builder: (context, i) => AnimatedBuilder(
          animation: controller,
          builder: (_, _) {
            final sel = controller.hasClients ? controller.selectedItem : controller.initialItem;
            final d = (i - sel).abs();
            return Center(
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: d == 0 ? 30 : 22,
                  fontWeight: d == 0 ? FontWeight.w700 : FontWeight.w500,
                  color: c.on.withValues(alpha: d == 0 ? 1 : d == 1 ? .55 : .28),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.frequency, style: TextStyle(fontSize: 22, height: 30 / 22, fontWeight: FontWeight.w600, color: c.on)),
        Text(s.frequencyPickerBody, style: TypeScale.bodySmall.copyWith(color: c.onv)),
        const SizedBox(height: 6),
        SizedBox(
          height: extent * 5,
          child: Stack(
            children: [
              Center(
                child: Container(
                  height: extent,
                  decoration: BoxDecoration(color: c.pric, borderRadius: BorderRadius.circular(extent / 2)),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _wheel(
                      controller: _numbers,
                      labels: [for (final v in _values) s.n(v)],
                      onSelected: (i) => setState(() => _value = _values[i]),
                    ),
                  ),
                  Expanded(
                    child: _wheel(
                      controller: _units,
                      labels: [s.minuteUnit, s.hourUnit],
                      onSelected: (i) => setState(() {
                        _hours = i == 1;
                        _value = _values.first == 1 && _hours ? 1 : 30;
                        _numbers.jumpToItem(_values.indexOf(_value));
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s.youWillBeReminded(_minutes),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w600, color: c.goldText),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            SakinaButton(label: s.cancel, kind: ButtonKind.text, foreground: c.onv, height: 52, onPressed: () => Navigator.of(context).pop()),
            const SizedBox(width: 12),
            Expanded(
              child: SakinaButton(label: s.done, height: 52, fontSize: 17, expand: true, onPressed: () => Navigator.of(context).pop(_minutes)),
            ),
          ],
        ),
      ],
    );
  }
}
