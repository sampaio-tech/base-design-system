import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/exports.dart';

@immutable
sealed class BaseRulerLayout {
  const BaseRulerLayout({
    required this.top,
    required this.beforeTicks,
    required this.beforeLabels,
    required this.bottom,
  });
  final double top, beforeTicks, beforeLabels, bottom;
}

final class BaseStandardRulerLayout extends BaseRulerLayout {
  const BaseStandardRulerLayout()
    : super(top: 40, beforeTicks: 22, beforeLabels: 10, bottom: 20);
}

final class BaseStandaloneRulerLayout extends BaseRulerLayout {
  const BaseStandaloneRulerLayout()
    : super(top: 18, beforeTicks: 20, beforeLabels: 17, bottom: 22);
}

final class BaseUnitRulerLayout extends BaseRulerLayout {
  const BaseUnitRulerLayout()
    : super(top: 40, beforeTicks: 20, beforeLabels: 17, bottom: 22);
}

final class BaseRulerWidget extends StatefulWidget {
  const BaseRulerWidget({
    super.key,
    required this.value,
    this.activeColor,
    this.layout = const BaseStandardRulerLayout(),
    this.valueStyle,
    this.unitStyle,
    this.tickStyle,
    this.focusNode,
    this.formatValue,
    this.formatTick,
    required this.unit,
    required this.factor,
    required this.step,
    required this.maximum,
    required this.onChange,
  }) : assert(
         step > 0 &&
             maximum >= step &&
             value >= step &&
             value <= maximum &&
             factor > 0,
       );
  final Color? activeColor;
  final BaseRulerLayout layout;
  final FocusNode? focusNode;
  final TextStyle? valueStyle, unitStyle, tickStyle;
  final String Function(double)? formatValue, formatTick;
  final int value, step, maximum;
  final double factor;
  final String unit;
  final ValueChanged<int> onChange;
  @override
  State<BaseRulerWidget> createState() => _BaseRulerWidgetState();
}

final class _BaseRulerWidgetState extends State<BaseRulerWidget> {
  double displacement = 0;
  int origin = 0;
  int? activePointer;
  int get value => widget.value;
  int get step => widget.step;
  int get maximum => widget.maximum;
  String get unit => widget.unit;
  double get factor => widget.factor;
  String formatted(int amount) =>
      widget.formatValue?.call(amount * factor) ??
      (amount * factor).toStringAsFixed(factor == 1 ? 0 : 1);
  String spoken(int amount) => '${formatted(amount)} $unit';
  String tick(int amount) => amount < step || amount > maximum
      ? ''
      : widget.formatTick?.call(amount * factor) ??
            (amount * factor).toStringAsFixed(0);
  void move(int direction) {
    final next = (value + direction * step).clamp(step, maximum);
    if (next != value) widget.onChange(next);
  }

  bool focused = false;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final accent = widget.activeColor ?? colors.accent;
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return Column(
      children: [
        SizedBox(height: widget.layout.top),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                formatted(value),
                style:
                    widget.valueStyle ??
                    BaseThemeWidget.of(context).typography
                        .style(BaseTextRole.display)
                        .copyWith(
                          color: colors.contentPrimary,
                          fontSize: 54,
                          height: 64 / 54,
                        ),
              ),
            ),
            Flexible(
              child: Text(
                ' $unit',
                style:
                    widget.unitStyle ??
                    BaseThemeWidget.of(context).typography
                        .style(BaseTextRole.display)
                        .copyWith(
                          color: colors.contentPrimary,
                          fontSize: 22,
                          height: 28 / 22,
                        ),
              ),
            ),
          ],
        ),
        SizedBox(height: widget.layout.beforeTicks),
        Semantics(
          value: spoken(value),
          increasedValue: value < maximum
              ? spoken((value + step).clamp(step, maximum))
              : null,
          decreasedValue: value > step
              ? spoken((value - step).clamp(step, maximum))
              : null,
          onIncrease: value < maximum
              ? () => widget.onChange((value + step).clamp(step, maximum))
              : null,
          onDecrease: value > step
              ? () => widget.onChange((value - step).clamp(step, maximum))
              : null,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  move(-direction),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  move(direction),
            },
            child: Focus(
              focusNode: widget.focusNode,
              onFocusChange: (value) => setState(() => focused = value),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: focused ? Border.all(color: accent) : null,
                ),
                child: Listener(
                  onPointerDown: (event) {
                    if (activePointer == null) {
                      activePointer = event.pointer;
                      origin = value;
                    }
                  },
                  onPointerCancel: (event) {
                    if (activePointer == event.pointer) {
                      activePointer = null;
                      widget.onChange(origin);
                    }
                  },
                  onPointerUp: (event) {
                    if (activePointer == event.pointer) {
                      activePointer = null;
                    }
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragStart: (_) {
                      origin = value;
                      displacement = 0;
                    },
                    onHorizontalDragUpdate: (event) {
                      displacement += event.delta.dx;

                      final spacing = (context.size?.width ?? 350) / 4;
                      final amount =
                          (origin -
                                  direction *
                                      (displacement / spacing).round() *
                                      step)
                              .clamp(step, maximum);
                      if (amount != value) {
                        widget.onChange(amount);
                      }
                    },

                    child: Column(
                      children: [
                        SizedBox(
                          height: 60,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (int i = 0; i <= 40; i++)
                                Container(
                                  width: i == 20 ? 3 : 1,
                                  height: i == 20
                                      ? 60
                                      : i % 10 == 0
                                      ? 38
                                      : 22,
                                  color: i == 20
                                      ? accent
                                      : colors.contentSecondary,
                                ),
                            ],
                          ),
                        ),
                        SizedBox(height: widget.layout.beforeLabels),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (int i = -2; i <= 2; i++)
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    tick(value + i * step),
                                    style:
                                        widget.tickStyle ??
                                        BaseThemeWidget.of(context).typography
                                            .style(BaseTextRole.labelMedium)
                                            .copyWith(
                                              fontSize: 14,
                                              height: 22 / 14,
                                              letterSpacing: 0,
                                              fontWeight: FontWeight.w500,
                                              color: colors.contentPrimary,
                                            ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: widget.layout.bottom),
      ],
    );
  }
}
