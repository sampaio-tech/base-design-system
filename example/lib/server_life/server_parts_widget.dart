import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'server_copy.dart';
import 'server_stage.dart';

const serviceGreen = Color(0xff00a76f);

final class ServiceLineWidget extends StatelessWidget {
  const ServiceLineWidget(
    this.icon,
    this.title, {
    super.key,
    this.detail,
    this.value,
    this.onTap,
    this.arrow = false,
  });
  final IconData icon;
  final String title;
  final String? detail, value;
  final VoidCallback? onTap;
  final bool arrow;
  @override
  Widget build(BuildContext context) => GymLineWidget(
    icon: icon,
    title: title,
    detail: detail,
    onTap: onTap,
    trailing: Flexible(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (value case final text?)
            Flexible(child: JourneyTextWidget(text, 16, 22, tracking: -.28)),
          if (arrow) ...[
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ],
      ),
    ),
  );
}

final class AmountWidget extends StatelessWidget {
  const AmountWidget(
    this.label,
    this.amount, {
    super.key,
    this.detail,
    this.onTap,
  });
  final String label, amount;
  final String? detail;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JourneyTextWidget(label, 14, 20, muted: true),
        JourneyTextWidget(amount, 44, 52, bold: true, tracking: -2.1),
        if (detail case final text?)
          JourneyTextWidget(text, 14, 20, muted: true),
      ],
    ),
  );
}

final class ServiceTitleWidget extends StatelessWidget {
  const ServiceTitleWidget(this.title, {super.key, required this.change});
  final String title;
  final ValueChanged<int> change;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: MaterialLocalizations.of(context).previousPageTooltip,
        onPressed: () => change(-1),
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(
        child: JourneyTextWidget(title, 23, 30, center: true, bold: true),
      ),
      IconButton(
        tooltip: MaterialLocalizations.of(context).nextPageTooltip,
        onPressed: () => change(1),
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
}

final class ServiceSummaryWidget extends StatelessWidget {
  const ServiceSummaryWidget(this.book, {super.key, this.onTap});
  final ShiftBook book;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context);
    return InkWell(
      onTap: onTap,
      child: MemberStatisticsWidget(
        values: [
          copy.money(book.income),
          '${copy.duration(book.minutes)} h',
          copy.money(book.hourly),
        ],
        labels: copy.stats,
      ),
    );
  }
}

final class ServiceHeadingWidget extends StatelessWidget {
  const ServiceHeadingWidget(this.title, {super.key, this.value});
  final String title;
  final String? value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 3, child: JourneyTextWidget(title, 22, 30, bold: true)),
      if (value case final text?)
        Flexible(
          flex: 2,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: JourneyTextWidget(text, 22, 30, bold: true),
          ),
        ),
    ],
  );
}

final class InputDialogWidget extends StatefulWidget {
  const InputDialogWidget({
    super.key,
    required this.label,
    required this.initial,
    this.numeric = false,
  });
  final String label, initial;
  final bool numeric;
  @override
  State<InputDialogWidget> createState() => _InputDialogWidgetState();
}

final class _InputDialogWidgetState extends State<InputDialogWidget> {
  late String value = widget.initial;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.label),
    content: TextFormField(
      initialValue: value,
      autofocus: true,
      maxLength: widget.numeric ? 9 : 32,
      keyboardType: widget.numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      onChanged: (text) => setState(() => value = text.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        onPressed:
            value.isEmpty ||
                widget.numeric &&
                    !RegExp(r'^\d{1,6}([.,]\d{1,2})?$').hasMatch(value)
            ? null
            : () => Navigator.pop(context, value),
        child: Text(MaterialLocalizations.of(context).saveButtonLabel),
      ),
    ],
  );
}
