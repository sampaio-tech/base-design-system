import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../strong/strong_tools_widget.dart';
import 'server_copy.dart';
import 'server_stage.dart';
import 'server_parts_widget.dart';

final class ServiceCalendarWidget extends StatelessWidget {
  const ServiceCalendarWidget({
    super.key,
    required this.book,
    required this.date,
    required this.onSelect,
    required this.change,
    required this.list,
    required this.open,
    required this.create,
    required this.style,
  });
  final ShiftBook book;
  final DateTime date;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> change;
  final VoidCallback list, create;
  final ValueChanged<Shift> open;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context);
    final start = DateTime(date.year, date.month).weekday - 1;
    final count = DateTime(date.year, date.month + 1, 0).day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServiceTitleWidget(copy.month(date), change: change),
        const SizedBox(height: 14),
        ServiceSummaryWidget(book, onTap: list),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final day in copy.week)
              Expanded(
                child: JourneyTextWidget(
                  day[0],
                  12,
                  18,
                  strong: true,
                  center: true,
                ),
              ),
          ],
        ),
        for (int week = 0; week < start + count; week += 7)
          Row(
            children: [
              for (int i = 1; i <= 7; i++)
                Expanded(
                  child: week + i <= start || week + i > start + count
                      ? const SizedBox.shrink()
                      : ServiceDayWidget(
                          day: DateTime(
                            date.year,
                            date.month,
                            week + i - start,
                          ),
                          selected: date.day == week + i - start,
                          amount: book
                              .filter(
                                (item) => item.day.day == week + i - start,
                              )
                              .income,
                          select: onSelect,
                        ),
                ),
            ],
          ),
        const SizedBox(height: 18),
        ServiceHeadingWidget(
          '${copy.week[date.weekday - 1]}, ${copy.date(date)}',
        ),
        const SizedBox(height: 11),
        for (final item in book.items.where((item) => item.day == date))
          ServiceLineWidget(
            Icons.local_cafe,
            item.job.location,
            detail:
                '${copy.service[item.dinner ? 1 : 0]} · ${copy.span(item.start, item.end)}',
            value: copy.money(item.income),
            arrow: true,
            onTap: () => open(item),
          ),
        MemberActionWidget(copy.register, onPressed: create, style: style),
      ],
    );
  }
}

final class ServiceDayWidget extends StatelessWidget {
  const ServiceDayWidget({
    super.key,
    required this.day,
    required this.selected,
    required this.amount,
    required this.select,
  });
  final DateTime day;
  final bool selected;
  final int amount;
  final ValueChanged<DateTime> select;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors,
        copy = ServerCopy.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '${copy.date(day)} · ${copy.money(amount)}',
      excludeSemantics: true,
      onTap: () => select(day),
      child: InkWell(
        onTap: () => select(day),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : BaseMotion.short.duration,
          margin: const EdgeInsets.all(2),
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: selected
                ? colors.contentPrimary
                : colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            children: [
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 13,
                  color: selected
                      ? colors.contentInverse
                      : colors.contentPrimary,
                ),
              ),
              if (amount != 0)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    copy.money(amount).substring(3),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selected ? colors.contentInverse : serviceGreen,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class ShiftEntryWidget extends StatelessWidget {
  const ShiftEntryWidget({
    super.key,
    required this.stage,
    required this.shift,
    required this.fields,
    required this.entry,
    required this.select,
    required this.press,
    required this.edit,
    required this.change,
    required this.note,
    required this.editNote,
  });
  final ServerStage stage;
  final Shift shift;
  final Set<int> fields;
  final TipEntry entry;
  final ValueChanged<TipField> select;
  final ValueChanged<String> press;
  final ValueChanged<int> edit;
  final ValueChanged<Shift> change;
  final String note;
  final VoidCallback editNote;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final hours = stage is ServerHours,
        tips = stage is ServerTips,
        review = stage is ServerReview;
    final service = copy.service[shift.dinner ? 1 : 0],
        time = copy.span(shift.start, shift.end),
        duration = copy.duration(shift.minutes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hours) ...[
          JourneyTextWidget(
            copy.date(shift.day),
            23,
            30,
            bold: true,
            center: true,
          ),
          const SizedBox(height: 2),
          for (int i = 0; i < 2; i++) ...[
            if (i > 0) const Divider(height: 1),
            ServiceLineWidget(
              i == 0 ? Icons.local_cafe : Icons.star,
              copy.settings[i],
              value: i == 0 ? shift.job.location : shift.job.role,
              onTap: () => edit(i),
              arrow: true,
            ),
          ],
          const SizedBox(height: 14),
          TrainingSegmentsWidget(
            labels: copy.service,
            index: shift.dinner ? 1 : 0,
            onSelect: (value) => change(
              shift.change(
                dinner: value == 1,
                start: value == 1 ? 1020 : 600,
                end: value == 1 ? 1380 : 960,
              ),
            ),
          ),
          const SizedBox(height: 14),
          StrongPanelWidget(
            vertical: 34,
            child: Row(
              children: [
                for (final (i, value) in [shift.start, shift.end].indexed) ...[
                  if (i == 1)
                    const SizedBox(
                      height: 42,
                      child: VerticalDivider(width: 1),
                    ),
                  Expanded(
                    child: InkWell(
                      onTap: () => edit(i + 2),
                      child: Column(
                        children: [
                          JourneyTextWidget(
                            copy.time(value),
                            20,
                            26,
                            bold: true,
                          ),
                          JourneyTextWidget(copy.times[i], 14, 20, muted: true),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          ServiceLineWidget(
            Icons.schedule,
            copy.pause,
            value: '${shift.pause} min',
            arrow: true,
            onTap: () => edit(4),
          ),
          const Divider(height: 1),
          ServiceLineWidget(
            Icons.payments,
            '${copy.wage} · $duration h',
            value: copy.money(shift.wage, precise: true),
          ),
          if (fields.contains(4))
            ServiceLineWidget(
              Icons.directions_run,
              copy.fields.last,
              value: '${shift.distance} km',
              arrow: true,
              onTap: () => edit(5),
            ),
          if (shift.minutes <= 0) MemberNoteWidget(copy.invalid),
        ] else ...[
          AmountWidget(
            tips
                ? copy.sources[entry.field.index]
                : review
                ? copy.total
                : '$service · ${shift.job.location}',
            copy.money(
              tips ? shift.amount(entry.field) : shift.income,
              precise: true,
            ),
            detail: tips || review ? null : '$time · $duration ${copy.hours}',
          ),
          SizedBox(
            height: tips
                ? 20
                : review
                ? 16
                : 18,
          ),
          if (review) ...[
            ServiceLineWidget(
              Icons.local_cafe,
              shift.job.location,
              detail: '$service · $time',
              value: copy.money(shift.income),
              arrow: true,
              onTap: () => edit(6),
            ),
            const Divider(height: 1),
          ],
          for (final field in TipField.choices)
            if (!tips ||
                fields.contains(field.index < 2 ? field.index : 3)) ...[
              MergeSemantics(
                child: Semantics(
                  button: tips ? true : null,
                  inMutuallyExclusiveGroup: tips,
                  checked: tips ? field == entry.field : null,
                  selected: tips ? field == entry.field : null,
                  child: ServiceLineWidget(
                    const [
                      Icons.payments,
                      Icons.credit_card,
                      Icons.description,
                    ][field.index],
                    copy.amounts[field.index],
                    value: copy.money(
                      shift.amount(field) * (field is TeamShare ? -1 : 1),
                      precise: true,
                    ),
                    onTap: tips ? () => select(field) : null,
                  ),
                ),
              ),
              if (!tips || field is! TeamShare) const Divider(height: 1),
            ],
          if (tips) ...[
            ServiceHeadingWidget(
              copy.net,
              value: copy.money(shift.net, precise: true),
            ),
            const SizedBox(height: 24),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['.', '0', '⌫'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    for (final key in row) ...[
                      if (key != row.first) const SizedBox(width: 8),
                      Expanded(
                        child: BasePressButtonWidget(
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.backgroundSecondary,
                            foregroundColor: colors.contentPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            minimumSize: const Size(0, 54),
                          ),
                          onPressed: () => press(key),
                          child: key == '⌫'
                              ? Icon(
                                  Icons.backspace_outlined,
                                  semanticLabel: copy.erase,
                                  size: 26,
                                )
                              : JourneyTextWidget(
                                  key == '.' && copy.portuguese ? ',' : key,
                                  22,
                                  28,
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (shift.net < 0) MemberNoteWidget(copy.invalid),
          ] else ...[
            ServiceLineWidget(
              Icons.schedule,
              review ? copy.wage : copy.amounts.last,
              value: copy.money(shift.wage, precise: true),
            ),
            SizedBox(height: review ? 22 : 13),
            if (review)
              MemberNoteWidget(
                copy.deduction(shift.share),
                icon: Icons.check_circle,
              )
            else ...[
              StrongPanelWidget(
                vertical: 34,
                child: MemberStatisticsWidget(
                  values: [
                    copy.money(shift.net),
                    copy.money(shift.hourly, precise: true),
                  ],
                  labels: [copy.net, copy.stats.last],
                ),
              ),
              const SizedBox(height: 19),
              ServiceHeadingWidget(copy.note),
              const SizedBox(height: 10),
              InkWell(
                onTap: editNote,
                child: JourneyTextWidget(note, 16, 23, muted: true),
              ),
            ],
          ],
        ],
      ],
    );
  }
}
