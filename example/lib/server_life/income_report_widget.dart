import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/training_media_widget.dart';
import '../gym/gym_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../strong/strong_tools_widget.dart';
import 'forecast_summary_widget.dart';
import 'ledger_widget.dart';
import 'server_copy.dart';
import 'server_stage.dart';
import 'server_parts_widget.dart';
import '../gym/report_chart_widget.dart';

final class IncomeReportWidget extends StatelessWidget {
  const IncomeReportWidget({
    super.key,
    required this.stage,
    required this.book,
    required this.date,
    required this.period,
    required this.filter,
    required this.changePeriod,
    required this.changeFilter,
    required this.open,
    required this.select,
    required this.navigate,
    required this.slip,
    required this.editSlip,
  });
  final ServerStage stage;
  final ShiftBook book;
  final DateTime date;
  final int period, filter;
  final int? slip;
  final ValueChanged<int> changePeriod, changeFilter, navigate;
  final ValueChanged<Shift> open;
  final ValueChanged<ServerStage> select;
  final VoidCallback editSlip;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context), totals = stage is ServerTotals;
    final start = ShiftBook.periodStart(date, period);
    final range = stage is ServerPayment && start.year != date.year
        ? '${copy.date(start)} ${start.year} – ${copy.date(date)} ${date.year}'
        : start.month == date.month
        ? copy.range(date, start.day, date.day)
        : '${copy.date(start)} – ${copy.date(date)}';
    final receipt = slip;
    late final declared = receipt == null
        ? copy.missingSlip
        : copy.money(receipt, precise: true);
    late final balance = receipt == null || !book.hasCompleteHours
        ? '—'
        : copy.money(receipt - book.wages, precise: true);
    late final rates = book.items.map((item) => item.job.rate).toSet();
    final ordered = book.items.reversed.toList();
    final days = [
      for (int i = 1; i <= 7; i++)
        book.filter((item) => item.day.weekday == i).average,
    ];
    final ranked = days.indexed.where((item) => item.$2 > 0).toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    String group(Shift item) => switch (filter) {
      1 => item.job.location,
      2 => item.job.role,
      _ => copy.service[item.dinner ? 1 : 0],
    };
    late final comparison = HourlyComparison(book, group);
    late final groups = comparison.groups;
    late final difference = comparison.difference;
    late final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(22) > 26;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stage is ServerShifts || totals) ...[
          TrainingSegmentsWidget(
            labels: copy.periods,
            index: period,
            onSelect: changePeriod,
          ),
          const SizedBox(height: 14),
          AmountWidget(
            '${copy.earnings} $range',
            copy.money(book.income, precise: true),
            detail:
                '${book.items.length} ${copy.shifts} · ${copy.duration(book.minutes)} ${copy.hours}',
            onTap: () =>
                select(totals ? const ServerShifts() : const ServerTotals()),
          ),
          if (totals) ...[
            const SizedBox(height: 28),
            InkWell(
              onTap: () => select(const ServerAverages()),
              child: ReportChartWidget(
                values: book.trend,
                labels: ordered.isEmpty
                    ? const []
                    : [
                        for (final item in [
                          ordered.first,
                          ordered[(ordered.length - 1) ~/ 2],
                          ordered.last,
                        ])
                          '${item.day.day} ${copy.months[item.day.month - 1].substring(0, 3)}',
                      ],
                description:
                    '${copy.composition}, $range, ${copy.money(book.income, precise: true)}',
                line: true,
                tint: serviceGreen,
              ),
            ),
            const SizedBox(height: 30),
            ServiceHeadingWidget(copy.composition),
            const SizedBox(height: 10),
            ServiceLineWidget(
              Icons.payments,
              copy.net,
              value: copy.money(book.income - book.wages),
              onTap: () => select(const ServerCompare()),
            ),
            const Divider(height: 1),
            ServiceLineWidget(
              Icons.schedule,
              copy.wage,
              value: copy.money(book.wages),
              onTap: () => select(const ServerPayment()),
            ),
            const Divider(height: 1),
            ServiceLineWidget(
              Icons.description,
              copy.check,
              onTap: () => select(const ServerPayment()),
              arrow: true,
            ),
          ] else ...[
            const SizedBox(height: 14),
            for (final (i, item) in book.items.indexed) ...[
              if (i > 0) const Divider(height: 1),
              ServiceLineWidget(
                item.dinner ? Icons.star : Icons.local_cafe,
                copy.date(item.day),
                detail: item.recordsHours
                    ? '${copy.service[item.dinner ? 1 : 0]} · ${copy.duration(item.minutes)} h'
                    : '${copy.service[item.dinner ? 1 : 0]} · ${copy.noHours}',
                value: copy.money(item.income),
                onTap: () => open(item),
                arrow: true,
              ),
            ],
          ],
        ] else if (stage is ServerAverages) ...[
          AmountWidget(copy.average, copy.money(book.average), detail: range),
          const SizedBox(height: 14),
          ReportChartWidget(
            values: [
              for (final value in days)
                ranked.isEmpty ? 0 : value / ranked.first.$2,
            ],
            labels: copy.week.map((label) => label[0]).toList(),
            description: copy.best,
            tint: const Color(0xff099765),
          ),
          const SizedBox(height: 18),
          ServiceHeadingWidget(copy.best),
          const SizedBox(height: 10),
          for (final (i, item) in ranked.take(3).indexed) ...[
            if (i > 0) const Divider(height: 1),
            ServiceLineWidget(
              const [Icons.star, Icons.bolt, Icons.local_cafe][i],
              copy.week[item.$1],
              value: copy.money(item.$2),
            ),
          ],
          const SizedBox(height: 22),
          MemberNoteWidget(copy.explanation, icon: Icons.bar_chart),
        ] else ...[
          ServiceTitleWidget(range, change: navigate),
          const SizedBox(height: 10),
          if (stage is ServerPayment) ...[
            AmountWidget(
              copy.expected,
              book.hasCompleteHours
                  ? copy.money(book.wages, precise: true)
                  : '—',
              fitAmount: compact || book.wages >= 1000000,
              detail: book.minutes == 0
                  ? (book.items.isEmpty ? copy.empty : copy.noHours)
                  : rates.length == 1
                  ? '${copy.duration(book.minutes)} ${copy.hours} × ${copy.money(rates.single)}'
                  : '${copy.duration(book.minutes)} ${copy.hours}',
            ),
            const SizedBox(height: 19),
            if (compact || declared.length > 12)
              GymLineWidget(
                icon: Icons.description,
                title: copy.payslip,
                detail: declared,
                onTap: editSlip,
              )
            else
              ServiceLineWidget(
                Icons.description,
                copy.payslip,
                value: declared,
                onTap: editSlip,
              ),
            const Divider(height: 1),
            if (compact || balance.length > 12)
              GymLineWidget(
                icon: Icons.check_circle,
                title: copy.difference,
                detail: balance,
              )
            else
              ServiceLineWidget(
                Icons.check_circle,
                copy.difference,
                value: balance,
              ),
            if (book.items.any((item) => !item.recordsHours))
              MemberNoteWidget(copy.partialPay),
            if (book.items.isNotEmpty) ...[
              const SizedBox(height: 22),
              MemberNoteWidget(
                copy.wageHint(book.income - book.wages),
                icon: Icons.payments,
              ),
            ],
          ] else ...[
            TrainingSegmentsWidget(
              labels: copy.filters,
              index: filter,
              onSelect: changeFilter,
            ),
            const SizedBox(height: 14),
            if (difference == null)
              MemberNoteWidget(copy.insufficientGroups)
            else if (comparison.tied)
              MemberNoteWidget(copy.hourlyTie)
            else
              AmountWidget(
                copy.highest,
                groups.first.$1,
                detail:
                    '${copy.money(difference, precise: true)} ${copy.moreHourly}',
              ),
            if (groups.isNotEmpty) ...[
              const SizedBox(height: 20),
              for (final (name, group) in groups) ...[
                if (compact) ...[
                  ServiceHeadingWidget(name),
                  JourneyTextWidget(
                    '${copy.money(group.hourly, precise: true)}/h',
                    18,
                    24,
                    bold: true,
                  ),
                ] else
                  ServiceHeadingWidget(
                    name,
                    value: '${copy.money(group.hourly, precise: true)}/h',
                  ),
                if (groups.length >= 2 &&
                    groups.last.$2.hourly >= 0 &&
                    groups.first.$2.hourly > 0) ...[
                  const SizedBox(height: 14),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: group.hourly / groups.first.$2.hourly,
                      minHeight: 10,
                      color: serviceGreen,
                      backgroundColor: BaseThemeWidget.of(
                        context,
                      ).colors.backgroundTertiary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
                const SizedBox(height: 19),
              ],
              for (final (i, group) in groups.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ServiceLineWidget(
                  groups.length < 2 || comparison.tied
                      ? Icons.schedule
                      : i == 0
                      ? Icons.star
                      : Icons.local_cafe,
                  group.$1,
                  detail:
                      '${copy.shiftCount(group.$2.items.length)} · ${copy.duration(group.$2.minutes)} h',
                  value: copy.money(group.$2.income),
                ),
              ],
            ],
          ],
        ],
        if (book.items.isEmpty && stage is! ServerPayment) ...[
          if (stage is ServerCompare) const SizedBox(height: 12),
          MemberNoteWidget(copy.empty),
        ],
      ],
    );
  }
}

final class IncomeForecastWidget extends StatelessWidget {
  const IncomeForecastWidget({
    super.key,
    required this.stage,
    required this.book,
    required this.date,
    required this.goal,
    required this.extra,
    required this.rate,
    required this.remaining,
    required this.adjust,
    required this.navigate,
    required this.edit,
    required this.simulate,
    required this.style,
  });
  final ServerStage stage;
  final ShiftBook book;
  final DateTime date;
  final int goal, extra, rate, remaining;
  final ValueChanged<int> adjust, navigate;
  final VoidCallback edit, simulate;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context), simulation = stage is ServerSimulation;
    final estimate = book.income + remaining * book.average,
        newIncome = estimate + extra * rate;
    final ratio = book.income / goal;
    final colors = BaseThemeWidget.of(context).colors;
    final month = copy.months[date.month - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!simulation) ...[
          if (stage is ServerForecast)
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).previousPageTooltip,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerStart,
                  onPressed: () => navigate(-1),
                  icon: const BaseIconWidget(BaseIconData.previous, size: 31),
                ),
                Expanded(
                  child: Text(
                    copy.month(date),
                    textAlign: TextAlign.center,
                    style: LedgerPalette.type(
                      21,
                      weight: FontWeight.w800,
                      color: colors.contentPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  onPressed: () => navigate(1),
                  icon: const BaseIconWidget(BaseIconData.following, size: 31),
                ),
              ],
            )
          else
            ServiceTitleWidget(copy.month(date), change: navigate),
          const SizedBox(height: 10),
        ],
        if (stage is ServerGoals) ...[
          const SizedBox(height: 28),
          Center(
            child: SizedBox.square(
              dimension: 230,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: ratio.clamp(0, 1),
                    color: const Color(0xff0ba978),
                    backgroundColor: colors.backgroundTertiary,
                    strokeWidth: 20,
                  ),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          JourneyTextWidget(
                            '${(ratio * 100).round()}%',
                            60,
                            68,
                            bold: true,
                            tracking: -2.2,
                          ),
                          JourneyTextWidget(copy.monthly, 16, 23),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 39),
          MemberStatisticsWidget(
            values: [
              copy.money(book.income),
              copy.money((goal - book.income).clamp(0, goal)),
            ],
            labels: copy.goalStats,
          ),
          const SizedBox(height: 18),
          ServiceLineWidget(
            Icons.track_changes,
            copy.goal,
            value: copy.money(goal),
            arrow: true,
            onTap: edit,
          ),
          const SizedBox(height: 22),
          MemberNoteWidget(
            copy.goalHint(goal - estimate),
            icon: Icons.bar_chart,
          ),
        ] else if (stage is ServerForecast)
          ForecastSummaryWidget(
            book: book,
            estimate: estimate,
            remaining: remaining,
            month: month,
            goal: goal,
            edit: edit,
            simulate: simulate,
          )
        else ...[
          AmountWidget(
            '${copy.illustrative} · $month',
            copy.money(estimate),
            detail: copy.sampleBasis(book.items.length, book.average),
          ),
          if (simulation) ...[
            const SizedBox(height: 18),
            ServiceHeadingWidget(copy.extras),
            const SizedBox(height: 28),
            Row(
              children: [
                for (final i in [-1, 0, 1])
                  if (i == 0)
                    Expanded(
                      child: JourneyTextWidget(
                        '$extra',
                        56,
                        68,
                        bold: true,
                        center: true,
                      ),
                    )
                  else
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: colors.backgroundSecondary,
                        foregroundColor: colors.contentPrimary,
                        minimumSize: const Size.square(48),
                      ),
                      onPressed: extra + i < 0 || extra + i > 30
                          ? null
                          : () => adjust(extra + i),
                      icon: Text(
                        i < 0 ? '−' : '+',
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 35),
            ServiceLineWidget(
              Icons.schedule,
              copy.perShift,
              value: copy.money(rate),
              onTap: edit,
            ),
            const Divider(height: 1),
            ServiceLineWidget(
              Icons.payments,
              copy.extra,
              value: copy.money(extra * rate),
            ),
            const SizedBox(height: 13),
            StrongPanelWidget(
              vertical: 32,
              child: AmountWidget(
                copy.newForecast,
                copy.money(newIncome),
                detail:
                    '${copy.money((newIncome - goal).abs())} ${newIncome >= goal ? copy.above : copy.below}',
              ),
            ),
          ],
        ],
      ],
    );
  }
}

final class OrganizationWidget extends StatelessWidget {
  const OrganizationWidget({
    super.key,
    required this.schedule,
    required this.job,
    required this.reminder,
    required this.checked,
    required this.items,
    required this.select,
    required this.edit,
    required this.open,
  });
  final bool schedule, checked;
  final ServiceJob job;
  final ReminderPreference? reminder;
  final ShiftBook items;
  final ValueChanged<ServerStage> select;
  final ValueChanged<Shift> open;
  final VoidCallback edit;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (schedule && items.items.isEmpty)
          MemberNoteWidget(copy.empty)
        else if (schedule) ...[
          ServiceHeadingWidget(
            copy.scheduleRange(items.items.last.day, items.items.first.day),
          ),
          const SizedBox(height: 10),
          for (final (i, item) in items.items.reversed.indexed) ...[
            if (i > 0) const Divider(height: 1),
            if (items.spansYears)
              GymLineWidget(
                icon: item.dinner ? Icons.star : Icons.local_cafe,
                title:
                    '${copy.week[item.day.weekday - 1]}, ${copy.fullDate(item.day)}',
                detail:
                    '${copy.service[item.dinner ? 1 : 0]} · ${copy.span(item.start, item.end)} · ${copy.duration(item.minutes)} h',
                trailing: const Icon(Icons.chevron_right, size: 18),
                onTap: () => open(item),
              )
            else
              ServiceLineWidget(
                item.dinner ? Icons.star : Icons.local_cafe,
                '${copy.week[item.day.weekday - 1].split("-").first}, ${item.day.day}',
                detail:
                    '${copy.service[item.dinner ? 1 : 0]} · ${copy.span(item.start, item.end)}',
                value: '${copy.duration(item.minutes)} h',
                arrow: true,
                onTap: () => open(item),
              ),
          ],
          const SizedBox(height: 10),
          StrongPanelWidget(
            vertical: 34,
            child: MemberStatisticsWidget(
              values: [
                '${items.items.length}',
                '${copy.duration(items.minutes)} h',
              ],
              labels: [copy.filters.first, copy.roster],
            ),
          ),
        ] else ...[
          ServiceHeadingWidget(copy.stats[1]),
          const SizedBox(height: 10),
          _MoreLineWidget(
            Icons.local_cafe,
            job.location,
            value: job.role,
            onTap: () => select(const ServerJob()),
          ),
          const Divider(height: 1),
          _MoreLineWidget(
            Icons.schedule,
            copy.roster,
            onTap: () => select(const ServerSchedule()),
          ),
          const Divider(height: 1),
          _MoreLineWidget(
            Icons.description,
            copy.payments,
            value: checked ? copy.checked : null,
            onTap: () => select(const ServerPayment()),
          ),
          const Divider(height: 1),
          _MoreLineWidget(Icons.payments, copy.expenses, onTap: edit),
          const SizedBox(height: 18),
          ServiceHeadingWidget(copy.preferences),
          const SizedBox(height: 10),
          _MoreLineWidget(
            Icons.description,
            copy.records,
            onTap: () => select(const ServerFields()),
          ),
          const Divider(height: 1),
          _MoreLineWidget(
            Icons.bolt,
            copy.entries[const ServerReminders().position],
            value: switch (reminder) {
              null => copy.reminderUnset,
              ReminderPreference(enabled: false) => copy.reminderOff,
              ReminderPreference(:final minute) => copy.time(minute),
            },
            onTap: () => select(const ServerReminders()),
          ),
          const Divider(height: 1),
          _MoreLineWidget(
            Icons.star,
            'ServerLife Premium',
            onTap: () => select(const ServerBenefits()),
          ),
        ],
      ],
    );
  }
}

final class _MoreLineWidget extends StatelessWidget {
  const _MoreLineWidget(
    this.icon,
    this.title, {
    this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 55),
        child: Row(
          children: [
            GymIconWidget(icon, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: OverflowBar(
                  alignment: value == null
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.spaceBetween,
                  spacing: 10,
                  overflowAlignment: OverflowBarAlignment.start,
                  overflowSpacing: 4,
                  children: [
                    JourneyTextWidget(title, 16, 22, tracking: -.25),
                    if (value case final text?)
                      JourneyTextWidget(text, 16, 22, tracking: -.28),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    ),
  );
}
