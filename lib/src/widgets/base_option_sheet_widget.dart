import 'package:flutter/material.dart';
import 'base_adaptive_sheet_widget.dart';
import 'base_selection_motion_widget.dart';

final class BaseOptionSheetWidget<T extends Object> extends StatelessWidget {
  const BaseOptionSheetWidget({
    super.key,
    required this.title,
    required this.options,
    required this.onSelect,
    this.selected,
  });
  final String title;
  final List<({T value, String label})> options;
  final T? selected;
  final ValueChanged<T> onSelect;
  static Future<V?> show<V extends Object>(
    BuildContext context, {
    required String title,
    required List<({V value, String label})> options,
    V? selected,
  }) => BaseAdaptiveSheetWidget.show<V>(
    context,
    preferredHeight: 92 + 56.0 * options.length,
    child: BaseOptionSheetWidget<V>(
      title: title,
      options: List.unmodifiable(options),
      selected: selected,
      onSelect: (value) =>
          Navigator.of(context, rootNavigator: true).pop(value),
    ),
  );
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      for (final item in options)
        ListTile(
          title: Text(item.label),
          selected: item.value == selected,
          onTap: () => onSelect(item.value),
          trailing: selected == null
              ? const Icon(Icons.chevron_right)
              : BaseSelectionMotionWidget(
                  selected: item.value == selected,
                  child: const Icon(Icons.check),
                ),
        ),
    ],
  );
}
