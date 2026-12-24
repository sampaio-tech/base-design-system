import 'package:flutter/material.dart';

import '../theme/exports.dart';

final class BaseWheelGroupWidget extends StatelessWidget {
  const BaseWheelGroupWidget({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return SizedBox(
      height: 290,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 58,
            decoration: BoxDecoration(
              color: colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Row(children: children),
        ],
      ),
    );
  }
}

final class BaseValueWheelWidget extends StatefulWidget {
  const BaseValueWheelWidget({
    super.key,
    required this.start,
    required this.end,
    required this.value,
    required this.onChange,
    this.label,
    this.style,
  });
  final TextStyle? style;
  final int start, end, value;
  final ValueChanged<int> onChange;
  final String Function(int)? label;
  @override
  State<BaseValueWheelWidget> createState() => _BaseValueWheelWidgetState();
}

final class _BaseValueWheelWidgetState extends State<BaseValueWheelWidget> {
  late final controller = FixedExtentScrollController(
    initialItem: widget.value - widget.start,
  );
  @override
  void didUpdateWidget(BaseValueWheelWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.value - widget.start;
    if (controller.hasClients &&
        index != controller.selectedItem &&
        (oldWidget.value != widget.value || oldWidget.start != widget.start)) {
      controller.jumpToItem(index);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListWheelScrollView.useDelegate(
    controller: controller,
    physics: const FixedExtentScrollPhysics(),
    itemExtent: 58,
    diameterRatio: 100,
    overAndUnderCenterOpacity: .3,
    onSelectedItemChanged: (index) => widget.onChange(index + widget.start),
    childDelegate: ListWheelChildBuilderDelegate(
      childCount: widget.end - widget.start + 1,
      builder: (context, index) {
        final number = widget.start + index;
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.label?.call(number) ?? '$number',
              style:
                  widget.style ??
                  BaseThemeWidget.of(context).typography
                      .style(BaseTextRole.labelMedium)
                      .copyWith(
                        fontSize: 24,
                        height: 32 / 24,
                        color: BaseThemeWidget.of(
                          context,
                        ).colors.contentPrimary,
                      ),
            ),
          ),
        );
      },
    ),
  );
}
