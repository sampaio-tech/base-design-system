import '../journey/fonts.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:base_design_system/base_design_system.dart';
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
    this.fitAmount = false,
    super.key,
    this.detail,
    this.onTap,
  });
  final String label, amount;
  final bool fitAmount;
  final String? detail;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final display = JourneyTextWidget(
      amount,
      usesDisplayFallback && amount.startsWith(r'R$') ? 42 : 44,
      52,
      bold: true,
      tracking: usesDisplayFallback && amount.startsWith(r'R$') ? -2.5 : -2.1,
    );
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyTextWidget(label, 14, 20, muted: true),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : BaseMotion.short.duration,
            child: KeyedSubtree(
              key: ValueKey(amount),
              child: fitAmount
                  ? FittedBox(fit: BoxFit.scaleDown, child: display)
                  : display,
            ),
          ),
          if (detail case final text?)
            JourneyTextWidget(text, 14, 20, muted: true),
        ],
      ),
    );
  }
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
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsets.zero,
        onPressed: () => change(-1),
        icon: const Icon(Icons.chevron_left),
      ),
      Expanded(
        child: JourneyTextWidget(
          title,
          24,
          30,
          center: true,
          bold: true,
          tracking: -.88,
        ),
      ),
      IconButton(
        tooltip: MaterialLocalizations.of(context).nextPageTooltip,
        alignment: AlignmentDirectional.centerEnd,
        padding: EdgeInsets.zero,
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
    final partial = book.items.any((item) => !item.recordsHours);
    final missing = partial && book.minutes == 0;
    final summary = InkWell(
      onTap: onTap,
      child: MemberStatisticsWidget(
        values: [
          copy.money(book.income),
          missing ? '—' : '${copy.duration(book.minutes)} h',
          missing ? '—' : copy.money(book.hourly),
        ],
        labels: copy.stats,
      ),
    );
    if (!partial) return summary;
    return Column(
      children: [
        summary,
        const SizedBox(height: 8),
        JourneyTextWidget(copy.timedOnly, 14, 20, muted: true),
      ],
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
    this.sheet = false,
    this.positive = false,
    this.maximum,
  });
  final String label, initial;
  final bool numeric, sheet, positive;
  final int? maximum;
  @override
  State<InputDialogWidget> createState() => _InputDialogWidgetState();
}

final class _InputDialogWidgetState extends State<InputDialogWidget> {
  late String value = widget.initial;
  bool get valid {
    if (value.isEmpty) return false;
    if (!widget.numeric) return true;
    if (widget.maximum case final limit?) {
      final number = int.tryParse(value, radix: 10);
      return number != null &&
          number >= (widget.positive ? 1 : 0) &&
          number <= limit;
    }
    return RegExp(r'^\d{1,6}([.,]\d{1,2})?$').hasMatch(value) &&
        (!widget.positive || TipEntry(digits: value).cents > 0);
  }

  bool closing = false;

  void finish(String? result) {
    if (!mounted || closing || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    closing = true;
    Navigator.pop(context, result);
  }

  void save() {
    if (valid) finish(value);
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final field = TextFormField(
      initialValue: widget.initial,
      autofocus: true,
      maxLength: widget.numeric ? 9 : 32,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => save(),
      keyboardType: widget.numeric
          ? TextInputType.numberWithOptions(decimal: widget.maximum == null)
          : TextInputType.text,
      onChanged: (text) => setState(() => value = text.trim()),
    );
    final cancel = TextButton(
      onPressed: () => finish(null),
      child: Text(labels.cancelButtonLabel),
    );
    final confirm = BasePressButtonWidget(
      onPressed: valid ? save : null,
      child: Text(labels.saveButtonLabel),
    );
    if (!widget.sheet) {
      return AlertDialog(
        title: Text(widget.label),
        content: field,
        actions: [cancel, confirm],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: JourneyTextWidget(widget.label, 22, 30, bold: true),
        ),
        const SizedBox(height: 14),
        field,
        const SizedBox(height: 16),
        confirm,
        cancel,
      ],
    );
  }
}

final class ServicePickerWidget extends StatefulWidget {
  const ServicePickerWidget({
    super.key,
    required this.initial,
    required this.time,
  });
  final DateTime initial;
  final bool time;
  @override
  State<ServicePickerWidget> createState() => _ServicePickerWidgetState();
}

final class _ServicePickerWidgetState extends State<ServicePickerWidget> {
  late DateTime selected = widget.initial;
  bool closing = false;

  void finish(DateTime? value) {
    if (!mounted || closing || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    closing = true;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 190,
        child: CupertinoDatePicker(
          initialDateTime: widget.initial,
          mode: widget.time
              ? CupertinoDatePickerMode.time
              : CupertinoDatePickerMode.date,
          use24hFormat: true,
          onDateTimeChanged: (value) => selected = value,
        ),
      ),
      BasePressButtonWidget(
        onPressed: () => finish(selected),
        child: Text(MaterialLocalizations.of(context).saveButtonLabel),
      ),
      TextButton(
        onPressed: () => finish(null),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
    ],
  );
}

final class IncomeGoalTargetWidget extends StatelessWidget {
  const IncomeGoalTargetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    const designUnit = 70 / 29;
    return Transform.translate(
      offset: const Offset(0, 1),
      child: Transform.rotate(
        angle: -.16,
        child: Transform.translate(
          offset: const Offset(designUnit, -designUnit),
          child: const GymIconWidget(
            Icons.track_changes,
            size: 36 * designUnit,
          ),
        ),
      ),
    );
  }
}
