part of 'macros_flow_widget.dart';

Future<T?> present<T>(BuildContext context, Widget content, double height) {
  final colors = Palette.of(context);
  return BaseAdaptiveSheetWidget.show<T>(
    context,
    preferredHeight: height,
    padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
    barrierColor: Colors.black54,
    cupertinoBarrierColor: const Color(0x85000000),
    usePrimarySurface: !colors.dark,
    child: BaseThemeWidget(
      data: BaseThemeWidget.of(context),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: colors.divider),
        child: content,
      ),
    ),
  );
}

final class SheetTitleWidget extends StatelessWidget {
  const SheetTitleWidget(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: LabelWidget(title, size: 24)),
      ControlWidget(
        BaseIconData.delete,
        MaterialLocalizations.of(context).closeButtonTooltip,
        () => Navigator.pop(context),
        size: 30,
        diameter: 36,
        background: Palette.of(context).divider,
      ),
    ],
  );
}

Future<void> message(BuildContext context, String title, String detail) =>
    present<void>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitleWidget(title),
          const SizedBox(height: 16),
          LabelWidget(detail, bold: false),
        ],
      ),
      218,
    );
Future<void> locked(BuildContext context) => message(
  context,
  'Plus',
  Copy.of(context)(
    'Locked in this local demo. No purchase is available.',
    'Bloqueado nesta demonstração local. Não há compras disponíveis.',
  ),
);
typedef Option = ({
  String title,
  BaseIconData? icon,
  Illustration? spot,
  bool locked,
});
Option option(
  String title, {
  BaseIconData? icon,
  Illustration? spot,
  bool locked = false,
}) => (title: title, icon: icon, spot: spot, locked: locked);
Future<int?> choose(BuildContext context, String title, List<Option> entries) =>
    present<int>(
      context,
      OptionsWidget(title, entries),
      106 + entries.length * (entries.first.spot == null ? 67.0 : 75.0),
    );

final class OptionsWidget extends StatelessWidget {
  const OptionsWidget(this.title, this.entries, {super.key});
  final String title;
  final List<Option> entries;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SheetTitleWidget(title),
      const SizedBox(height: 12),
      for (final (index, item) in entries.indexed) ...[
        TapWidget(
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: item.spot == null ? 66 : 74),
            child: Row(
              children: [
                if (item.spot != null)
                  SpotWidget(item.spot!)
                else if (item.icon != null)
                  BaseIconWidget(item.icon!)
                else
                  SpotWidget(
                    Illustration.copy,
                    size: 24,
                    color: Palette.of(context).ink,
                  ),
                const SizedBox(width: 20),
                Expanded(child: LabelWidget(item.title, size: 17)),
                if (item.locked) ...[
                  const BaseIconWidget(BaseIconData.lock, size: 18),
                  const SizedBox(width: 6),
                  const LabelWidget('Plus', size: 14),
                ],
                const BaseIconWidget(BaseIconData.following, size: 26),
              ],
            ),
          ),
          () => Navigator.pop(context, index),
        ),
        if (index < entries.length - 1)
          RuleWidget(start: item.spot == null ? 44 : 64),
      ],
    ],
  );
}

final class MonthWidget extends StatefulWidget {
  const MonthWidget(this.day, this.today, {super.key});
  final DateTime day, today;
  @override
  State<MonthWidget> createState() => _MonthWidgetState();
}

final class _MonthWidgetState extends State<MonthWidget> {
  late DateTime month = DateTime(widget.day.year, widget.day.month);
  void shift(int offset) =>
      setState(() => month = DateTime(month.year, month.month + offset));
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final colors = Palette.of(context);
    final first = month.weekday % 7;
    final length = DateUtils.getDaysInMonth(month.year, month.month);
    return Column(
      children: [
        SheetTitleWidget(copy.calendar),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: LabelWidget(
                '${copy.month(month)}${copy(" ", " de ")}${month.year}',
                size: 19,
              ),
            ),
            ControlWidget(
              BaseIconData.previous,
              copy('Previous month', 'Mês anterior'),
              () => shift(-1),
              size: 32,
            ),
            const SizedBox(width: 8),
            ControlWidget(
              BaseIconData.following,
              copy('Next month', 'Próximo mês'),
              () => shift(1),
              size: 32,
            ),
          ],
        ),
        SizedBox(
          height: 48,
          child: Row(
            children: [
              for (final day in copy.days)
                Expanded(
                  child: LabelWidget(
                    day[0],
                    center: true,
                    size: 14,
                    color: colors.sub,
                  ),
                ),
            ],
          ),
        ),
        for (int week = 0; week * 7 < first + length; week++)
          Row(
            children: [
              for (int column = 0; column < 7; column++)
                Expanded(
                  child: DateCellWidget(
                    month,
                    week * 7 + column - first + 1,
                    length,
                    widget.day,
                  ),
                ),
            ],
          ),
        const SizedBox(height: 20),
        ActionWidget(
          copy.today,
          () => Navigator.pop(context, widget.today),
          secondary: true,
        ),
      ],
    );
  }
}

final class DateCellWidget extends StatelessWidget {
  const DateCellWidget(
    this.month,
    this.number,
    this.length,
    this.selected, {
    super.key,
  });
  final DateTime month, selected;
  final int number, length;
  @override
  Widget build(BuildContext context) {
    if (number < 1 || number > length) return const SizedBox();
    final date = DateTime(month.year, month.month, number);
    final active = date == selected;
    final colors = Palette.of(context);
    return TapWidget(
      AnimatedContainer(
        duration: motion(context),
        width: 43,
        height: 43,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? colors.coral : Colors.transparent,
        ),
        child: LabelWidget(
          '$number',
          size: 17,
          color: active ? colors.onAction : colors.ink,
          bold: active,
        ),
      ),
      () => Navigator.pop(context, date),
      selected: active,
      label: MaterialLocalizations.of(context).formatFullDate(date),
    );
  }
}

typedef InputResult = ({String name, List<double> values});
Future<InputResult?> editValues(
  BuildContext context,
  String title,
  List<String> labels,
  List<num> initial, {
  String? name,
  bool fractions = false,
  bool split = false,
  bool food = false,
}) => present<InputResult>(
  context,
  FieldsWidget(title, labels, initial, name, split, fractions, food),
  198 + initial.length * 76 + (name != null ? 78 : 0),
);
double? amount(String raw) {
  if (!RegExp(r'^[0-9]{1,6}([.,][0-9]{1,2})?$').hasMatch(raw.trim())) {
    return null;
  }
  return double.tryParse(raw.trim().replaceAll(',', '.'));
}

final class FieldsWidget extends StatefulWidget {
  const FieldsWidget(
    this.title,
    this.labels,
    this.initial,
    this.name,
    this.split,
    this.fractions,
    this.food, {
    super.key,
  });
  final String title;
  final List<String> labels;
  final List<num> initial;
  final String? name;
  final bool split, fractions, food;
  @override
  State<FieldsWidget> createState() => _FieldsWidgetState();
}

final class _FieldsWidgetState extends State<FieldsWidget> {
  late String name = widget.name ?? '';
  late final values = <double?>[
    for (final value in widget.initial) value.toDouble(),
  ];
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final numbers = values.whereType<double>().toList();
    final valid =
        (widget.name == null || name.trim().isNotEmpty) &&
        numbers.length == values.length &&
        (widget.fractions || numbers.every((v) => v == v.round())) &&
        (widget.split
            ? numbers.reduce((a, b) => a + b) == 100
            : widget.food
            ? numbers.first > 0
            : numbers.every((v) => v > 0));
    return Column(
      children: [
        SheetTitleWidget(widget.title),
        if (widget.name != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: TextFormField(
              initialValue: name,
              decoration: InputDecoration(
                labelText: copy('Name', 'Nome'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => name = value),
            ),
          ),
        for (final (index, label) in widget.labels.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: TextFormField(
              initialValue: copy.number(widget.initial[index]),
              keyboardType: TextInputType.numberWithOptions(
                decimal: widget.fractions,
              ),
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  setState(() => values[index] = amount(value)),
            ),
          ),
        if (widget.split)
          LabelWidget(
            copy('Total must equal 100%', 'O total deve ser 100%'),
            size: 14,
            bold: false,
          ),
        const SizedBox(height: 20),
        ActionWidget(
          copy.save,
          valid
              ? () => Navigator.pop<InputResult>(context, (
                  name: name.trim(),
                  values: List<double>.unmodifiable(numbers),
                ))
              : null,
        ),
      ],
    );
  }
}
