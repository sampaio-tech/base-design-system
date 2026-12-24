import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'server_copy.dart';
import 'server_stage.dart';
import '../journey/fonts.dart';
import '../journey/copy.dart';
import '../hevy/hevy_stage.dart';
import '../hevy/hevy_copy.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_copy.dart';
import '../hevy/membership_widget.dart';
import '../strong/strong_copy.dart';
import '../gym/gym_stage.dart';
import '../gym/gym_subscription_widget.dart';
import 'server_parts_widget.dart';
import 'service_setup_widget.dart';
import 'shift_entry_widget.dart';
import 'income_report_widget.dart';

final class ServerGroupWidget extends StatelessWidget {
  const ServerGroupWidget({super.key, required this.onOpen});
  final ValueChanged<ServerStage> onOpen;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BaseSectionHeaderWidget(title: 'ServerLife'),
        Text(copy.demo, style: Theme.of(context).textTheme.bodySmall),
        for (final stage in const [
          ServerWelcome(),
          ServerCalendar(),
          ServerHours(),
          ServerForecast(),
          ServerTotals(),
          ServerMore(),
          ServerBenefits(),
        ])
          FilledButton.tonal(
            key: ValueKey(stage),
            onPressed: () => onOpen(stage),
            child: Text(copy.entries[stage.position]),
          ),
        ExpansionTile(
          key: const PageStorageKey('serverLife'),
          tilePadding: EdgeInsets.zero,
          title: Text(JourneyCopy.of(context).screenIndex),
          children: [
            for (final (index, stage) in ServerStage.order.indexed)
              ListTile(
                key: ValueKey('serverLife/screen/$index'),
                leading: Text('${index + 1}'),
                title: Text(copy.entries[index]),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(stage),
              ),
          ],
        ),
      ],
    );
  }
}

final class ServerFlowWidget extends StatefulWidget {
  const ServerFlowWidget({
    super.key,
    required this.initial,
    required this.onExit,
    this.photos,
  });
  final ServerStage initial;
  final VoidCallback onExit;
  final ServerPhotos? photos;
  @override
  State<ServerFlowWidget> createState() => _ServerFlowWidgetState();
}

final class _ServerFlowWidgetState extends State<ServerFlowWidget> {
  late ServerStage stage = widget.initial;
  List<ServerStage> stack = const [];
  ServiceJob? initialJob;
  late ServiceJob job;
  late ShiftBook book, schedule;
  late Shift draft;
  Shift? original;
  DateTime date = DateTime(2026, 6, 14);
  int profile = 0,
      alert = 1395,
      period = 1,
      filter = 0,
      goal = 540000,
      extra = 2,
      rate = 24000,
      remaining = 11,
      slip = 90000,
      expenses = 0;
  bool enabled = true, checked = false;
  Set<int> fields = const {0, 1, 2, 3}, groups = const {0, 1};
  TipEntry entry = const TipEntry();
  Subscription plan = const Annual();

  ServerCopy get copy => ServerCopy.of(context);
  String title(ServerStage item) => copy.entries[item.position];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialJob != null) return;
    job = ServiceJob(role: copy.roles.first);
    initialJob = job;

    book = ShiftBook.sample(job, note: copy.sample);
    draft = book.items.first;
    original = draft;
    schedule = ShiftBook([
      for (final day in [16, 17, 19, 20, 21])
        Shift(
          day: DateTime(2026, 6, day),
          job: job,
          dinner: day > 17,
          start: day > 17 ? 1020 : 600,
          end: day > 17 ? 1380 : 960,
          cash: 0,
          card: 0,
          share: 0,
        ),
    ]);
  }

  void go(ServerStage next) {
    if (stage == next) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      stack = List.unmodifiable([...stack, stage]);
      stage = next;
    });
  }

  void back() {
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      stage = stack.last;
      stack = List.unmodifiable(stack.take(stack.length - 1));
    });
  }

  void root(ServerStage value) => setState(() {
    stage = value;
    stack = const [];
  });
  void closePremium() {
    while (stack.isNotEmpty &&
        (stage is ServerBenefits ||
            stage is ServerComparison ||
            stage is ServerSubscription)) {
      back();
    }
    if (stage is ServerBenefits ||
        stage is ServerComparison ||
        stage is ServerSubscription) {
      widget.onExit();
    }
  }

  Future<void> explain(String heading, {String? message}) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(heading),
      content: Text(message ?? copy.demo),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  Future<String?> edit(String label, String value, {bool numeric = false}) =>
      showDialog<String>(
        context: context,
        builder: (_) =>
            InputDialogWidget(label: label, initial: value, numeric: numeric),
      );
  Future<int?> amount(String label, int value) async {
    final text = await edit(
      label,
      (value / 100).toStringAsFixed(2),
      numeric: true,
    );
    if (text == null) return null;
    return (double.parse(text.replaceAll(',', '.')) * 100).round();
  }

  Future<int?> time(int value) async {
    final next = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60),
    );
    return next == null ? null : next.hour * 60 + next.minute;
  }

  Future<void> setTime() async {
    final value = await time(alert);
    if (mounted && value != null) {
      setState(() => alert = value);
    }
  }

  Future<void> connect(String label) async {
    await explain(label);
    if (mounted) go(const ServerReminders());
  }

  Set<int> toggle(Set<int> values, int index) => Set.unmodifiable(
    values.contains(index) ? ({...values}..remove(index)) : {...values, index},
  );
  void choose(int index) {
    if (stage is ServerJob) {
      editJob(index);
      return;
    }
    setState(() {
      if (stage is ServerProfile) {
        profile = index;
        job = job.change(role: copy.roles[index]);
      } else if (stage is ServerFields) {
        fields = toggle(fields, index);
      } else {
        groups = toggle(groups, index);
      }
    });
  }

  Future<void> editJob(int index, {bool shift = false}) async {
    final label = copy.settings[index];
    var next = shift ? draft.job : job;
    if (index < 2) {
      final text = await edit(label, index == 0 ? next.location : next.role);
      if (text == null) return;
      next = index == 0 ? next.change(location: text) : next.change(role: text);
    } else if (index == 2) {
      final value = await amount(label, next.rate);
      if (value == null) return;
      next = next.change(rate: value);
    } else if (index == 3) {
      final value = await showDialog<int>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(label),
          children: [
            for (final (i, name) in copy.cycle.indexed)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, i),
                child: Text(name),
              ),
          ],
        ),
      );
      if (value == null) return;
      next = next.change(cycle: value);
    } else {
      await explain(label, message: 'Real (BRL)');
      return;
    }
    if (!mounted) return;
    setState(() {
      if (shift) {
        draft = draft.change(job: next);
      } else {
        job = next;
      }
    });
  }

  void setupDone() {
    if (stack.lastOrNull is ServerMore) {
      back();
    } else {
      go(const ServerCalendar());
    }
  }

  void open(Shift item) {
    original = item;
    draft = item;
    date = item.day;
    entry = const TipEntry();
    go(const ServerDetail());
  }

  void create() {
    original = null;
    draft = Shift(day: date, job: job, cash: 0, card: 0, share: 0);
    entry = const TipEntry();
    go(const ServerHours());
  }

  void change(Shift value) => setState(() => draft = value);
  Future<void> editShift(int index) async {
    if (index < 2) {
      await editJob(index, shift: true);
      return;
    }
    if (index == 6) {
      go(const ServerHours());
      return;
    }
    if (index < 4) {
      final value = await time(index == 2 ? draft.start : draft.end);
      if (value != null && mounted) {
        change(
          index == 2 ? draft.change(start: value) : draft.change(end: value),
        );
      }
      return;
    }
    final text = await edit(
      index == 4 ? copy.pause : copy.fields.last,
      '${index == 4 ? draft.pause : draft.distance}',
      numeric: true,
    );
    final value = int.tryParse(text ?? '');
    if (value != null && mounted) {
      change(
        index == 4 ? draft.change(pause: value) : draft.change(distance: value),
      );
    }
  }

  void enterTips() {
    if (!fields.contains(0) && !fields.contains(1) && !fields.contains(3)) {
      go(const ServerReview());
      return;
    }
    entry = TipEntry(
      field: fields.contains(1)
          ? const CardTips()
          : fields.contains(0)
          ? const CashTips()
          : const TeamShare(),
    );
    go(const ServerTips());
  }

  void press(String key) {
    setState(() {
      entry = entry.press(key);
      draft = draft.update(entry.field, entry.cents);
    });
  }

  void save() {
    book = book.save(draft, replacing: original);
    if (original != null) {
      schedule = schedule.filter((item) => item != original);
    }
    date = draft.day;
    checked = false;
    root(const ServerCalendar());
  }

  void moveMonth(int direction) {
    setState(() {
      date = DateTime(date.year, date.month + direction, 14);
    });
  }

  void movePeriod(int direction) {
    setState(() {
      date = period == 2
          ? DateTime(date.year, date.month + direction + 1, 0)
          : date.add(Duration(days: direction * (period == 0 ? 7 : 14)));
    });
  }

  Future<void> editGoal() async {
    final next = await amount(copy.goal, goal);
    if (mounted && next != null && next > 0) setState(() => goal = next);
  }

  Future<void> editSlip() async {
    final next = await amount(copy.payslip, slip);
    if (mounted && next != null) {
      setState(() {
        slip = next;
        checked = false;
      });
    }
  }

  Future<void> editRate() async {
    final next = await amount(copy.perShift, rate);
    if (mounted && next != null) setState(() => rate = next);
  }

  void addPlanned() {
    for (int i = 0; i < extra; i++) {
      schedule = schedule.save(
        Shift(
          day: (schedule.items.firstOrNull?.day ?? date).add(
            const Duration(days: 1),
          ),
          job: job,
          cash: 0,
          card: 0,
          share: 0,
        ),
      );
    }
    go(const ServerSchedule());
  }

  Future<void> addSchedule() async {
    final day = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (mounted && day != null) {
      setState(
        () => schedule = schedule.save(
          Shift(day: day, job: job, cash: 0, card: 0, share: 0),
        ),
      );
    }
  }

  Future<void> options() async {
    final choices = stage is ServerForecast
        ? null
        : const <ServerStage>[
            ServerShifts(),
            ServerTotals(),
            ServerCompare(),
            ServerAverages(),
            ServerPayment(),
            ServerSchedule(),
            ServerGoals(),
            ServerBenefits(),
          ];
    if (choices == null) {
      final text = await edit(copy.shifts, '$remaining', numeric: true);
      final value = int.tryParse(text ?? '');
      if (mounted && value != null && value <= 31) {
        setState(() => remaining = value);
      }
      return;
    }
    final next = await showDialog<ServerStage>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(copy.change),
        children: [
          for (final option in choices)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, option),
              child: Text(title(option)),
            ),
        ],
      ),
    );
    if (next != null && mounted) go(next);
  }

  Future<void> changePeriod() async {
    final next = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(copy.change),
        children: [
          for (final (i, label) in copy.periods.indexed)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, i),
              child: Text(label),
            ),
        ],
      ),
    );
    if (mounted && next != null) setState(() => period = next);
  }

  @override
  Widget build(BuildContext context) {
    final current = stage,
        theme = BaseThemeWidget.of(context),
        member = MemberCopy.of(context),
        access = HevyCopy.of(context),
        padding = MediaQuery.paddingOf(context),
        training = StrongCopy.of(context);
    final style = primaryActionStyle(
      context,
      TextStyle(
        fontFamily: theme.typography.familyFor(BaseTextRole.labelLarge),
        fontFamilyFallback: const ['Inter'],
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: -.15,
      ),
    );
    final tab = switch (current) {
      ServerCalendar() || ServerShifts() => 0,
      ServerForecast() => 1,
      ServerTotals() || ServerAverages() => 2,
      ServerGoals() => 3,
      ServerMore() => 4,
      _ => null,
    };
    final large =
        current is ServerWelcome || (tab != null && current is! ServerAverages);
    final setup =
        current is ServerProfile ||
        current is ServerFields ||
        current is ServerJob;
    final heading = switch (current) {
      ServerWelcome() || ServerAccount() || ServerCalendar() => 'ServerLife',
      ServerDetail() => copy.date(draft.day),
      ServerSubscription() => 'ServerLife Premium',
      _ => title(current),
    };
    final annual = plan is Annual;
    final secondary = current is ServerWelcome || current is ServerReminders;
    final gap = switch (current) {
      ServerWelcome() => 38.0,
      ServerCalendar() ||
      ServerForecast() ||
      ServerGoals() ||
      ServerPayment() ||
      ServerCompare() => 6.0,
      ServerHours() => 17.0,
      ServerAccount() => 17.0,
      ServerMore() || ServerSchedule() => 22.0,
      _ => 18.0,
    };
    final month = book.month(date), range = book.period(date, period);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: current is ServerBenefits || current is ServerComparison
          ? GymSubscriptionWidget(
              stage: current is ServerBenefits
                  ? const GymPremium()
                  : const GymCompare(),
              photo: null,
              plan: plan,
              onSelect: (value) => setState(() => plan = value),
              onOpen: (value) => go(
                value is GymCompare
                    ? const ServerComparison()
                    : const ServerBenefits(),
              ),
              onClose: closePremium,
              onBack: back,
              onExplain: explain,
              onSubscribe: () => go(const ServerSubscription()),
              style: style,
              content: (
                name: 'ServerLife Premium',
                headline: copy.premium,
                features: copy.features,
                icons: const [
                  Icons.payments,
                  Icons.bar_chart,
                  Icons.track_changes,
                  Icons.schedule,
                  Icons.description,
                ],
                center: Icons.track_changes,
                last: Icons.schedule,
              ),
            )
          : Scaffold(
              backgroundColor: theme.colors.backgroundPrimary,
              bottomNavigationBar: tab == null
                  ? null
                  : TrainingTabsWidget(
                      index: tab,
                      titles: copyTabs(copy),
                      symbols: const [
                        Icons.calendar_today,
                        Icons.monitor_heart_outlined,
                        Icons.bar_chart,
                        Icons.star_border,
                        Icons.menu,
                      ],
                      onSelect: (i) => go(
                        const [
                          ServerCalendar(),
                          ServerForecast(),
                          ServerTotals(),
                          ServerGoals(),
                          ServerMore(),
                        ][i],
                      ),
                    ),
              body: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  padding.top.clamp(47, double.infinity),
                  20,
                  tab != null
                      ? 0
                      : padding.bottom.clamp(
                          secondary
                              ? 15
                              : current is ServerSubscription
                              ? 12
                              : 32,
                          double.infinity,
                        ),
                ),
                child: CustomScrollView(
                  key: ValueKey(current),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              if (current is ServerSubscription)
                                const SizedBox(
                                  width: 48,
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: GymIconWidget(Icons.star, size: 30),
                                  ),
                                )
                              else if (!large)
                                BackButton(onPressed: back),
                              if (setup) ...[
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: current.position / 3,
                                    minHeight: 5,
                                    backgroundColor:
                                        theme.colors.backgroundTertiary,
                                    color: theme.colors.contentPrimary,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                JourneyTextWidget(
                                  '${current.position} ${copy.ofLabel} 3',
                                  14,
                                  20,
                                  muted: true,
                                ),
                              ] else ...[
                                Expanded(
                                  child: JourneyTextWidget(
                                    heading,
                                    large ? 26 : 20,
                                    32,
                                    bold: true,
                                    center: !large,
                                    tracking: -.8,
                                  ),
                                ),
                                switch (current) {
                                  ServerAccount() ||
                                  ServerReminders() => TextButton(
                                    onPressed: current is ServerAccount
                                        ? () => go(const ServerReminders())
                                        : setupDone,
                                    child: JourneyTextWidget(
                                      access.skip,
                                      15,
                                      21,
                                      muted: true,
                                    ),
                                  ),
                                  ServerCalendar() ||
                                  ServerShifts() => IconButton(
                                    tooltip: copy.add,
                                    onPressed: create,
                                    icon: const Icon(Icons.add),
                                  ),
                                  ServerSchedule() => IconButton(
                                    tooltip: copy.add,
                                    onPressed: addSchedule,
                                    icon: const Icon(Icons.add),
                                  ),
                                  ServerGoals() => IconButton(
                                    tooltip: copy.goal,
                                    onPressed: editGoal,
                                    icon: const Icon(Icons.add),
                                  ),
                                  ServerDetail() ||
                                  ServerPayment() => IconButton(
                                    tooltip: member.edit,
                                    onPressed: current is ServerDetail
                                        ? () => go(const ServerHours())
                                        : editSlip,
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  ServerTotals() ||
                                  ServerMore() ||
                                  ServerForecast() ||
                                  ServerAverages() ||
                                  ServerCompare() => IconButton(
                                    tooltip: copy.change,
                                    onPressed: current is ServerCompare
                                        ? changePeriod
                                        : options,
                                    icon: const Icon(Icons.tune),
                                  ),
                                  ServerTips() ||
                                  ServerHours() ||
                                  ServerReview() ||
                                  ServerSimulation() ||
                                  ServerSubscription() => CloseButton(
                                    onPressed: current is ServerSubscription
                                        ? closePremium
                                        : current is ServerSimulation
                                        ? back
                                        : () => root(const ServerCalendar()),
                                  ),
                                  _ => const SizedBox.square(dimension: 48),
                                },
                              ],
                            ],
                          ),
                          SizedBox(height: gap),
                          switch (current) {
                            ServerWelcome() ||
                            ServerProfile() ||
                            ServerFields() ||
                            ServerJob() ||
                            ServerAccount() ||
                            ServerReminders() => ServiceSetupWidget(
                              stage: current,
                              job: job,
                              book: book,
                              photos: widget.photos,
                              profile: profile,
                              fields: fields,
                              groups: groups,
                              alert: alert,
                              enabled: enabled,
                              choose: choose,
                              connect: connect,
                              setTime: setTime,
                              toggle: () => setState(() => enabled = !enabled),
                            ),
                            ServerCalendar() => ServiceCalendarWidget(
                              book: month,
                              date: date,
                              onSelect: (value) => setState(() => date = value),
                              change: moveMonth,
                              list: () => go(const ServerShifts()),
                              open: open,
                              create: create,
                              style: style,
                            ),
                            ServerDetail() ||
                            ServerHours() ||
                            ServerTips() ||
                            ServerReview() => ShiftEntryWidget(
                              stage: current,
                              shift: draft,
                              fields: fields,
                              entry: entry,
                              select: (field) => setState(
                                () => entry = TipEntry(field: field),
                              ),
                              press: press,
                              edit: editShift,
                              change: change,
                              note: draft.note.isEmpty ? copy.note : draft.note,
                              editNote: () async {
                                final value = await edit(copy.note, draft.note);
                                if (mounted && value != null) {
                                  setState(() {
                                    final updated = draft.change(note: value);
                                    if (book.items.contains(original)) {
                                      book = book.save(
                                        updated,
                                        replacing: original,
                                      );
                                      original = updated;
                                    } else if (schedule.items.contains(
                                      original,
                                    )) {
                                      schedule = schedule.save(
                                        updated,
                                        replacing: original,
                                      );
                                      original = updated;
                                    }
                                    draft = updated;
                                  });
                                }
                              },
                            ),
                            ServerForecast() ||
                            ServerGoals() ||
                            ServerSimulation() => IncomeForecastWidget(
                              stage: current,
                              book: month,
                              date: date,
                              goal: goal,
                              extra: extra,
                              rate: rate,
                              remaining: remaining,
                              adjust: (value) => setState(() => extra = value),
                              navigate: moveMonth,
                              edit: current is ServerSimulation
                                  ? editRate
                                  : editGoal,
                              simulate: () => go(const ServerSimulation()),
                              style: style,
                            ),
                            ServerShifts() ||
                            ServerTotals() ||
                            ServerAverages() ||
                            ServerCompare() ||
                            ServerPayment() => IncomeReportWidget(
                              stage: current,
                              book: range,
                              date: date,
                              period: period,
                              filter: filter,
                              changePeriod: (value) =>
                                  setState(() => period = value),
                              changeFilter: (value) =>
                                  setState(() => filter = value),
                              open: open,
                              select: go,
                              navigate: movePeriod,
                              slip: slip,
                              editSlip: editSlip,
                            ),
                            ServerMore() ||
                            ServerSchedule() => OrganizationWidget(
                              schedule: current is ServerSchedule,
                              job: job,
                              alert: alert,
                              checked: checked,
                              items: schedule,
                              select: go,
                              edit: () async {
                                final value = await amount(
                                  copy.expenses,
                                  expenses,
                                );
                                if (mounted && value != null) {
                                  setState(() => expenses = value);
                                }
                              },
                              open: open,
                            ),
                            ServerSubscription() => MembershipWidget(
                              stage: const HevyConfirm(),
                              plan: annual
                                  ? const AnnualMembership()
                                  : const MonthlyMembership(),
                              onSelect: (_) {},
                              change: () => go(const ServerBenefits()),
                            ),
                            _ => const SizedBox.shrink(),
                          },
                        ],
                      ),
                    ),
                    if (current is ServerWelcome)
                      BaseStepActionsWidget(
                        primary: training.start,
                        style: style,
                        onPressed: () => go(const ServerProfile()),
                        secondary: training.existing,
                        onSecondary: () => go(const ServerAccount()),
                      ),
                    if (setup)
                      BaseStepActionsWidget(
                        primary: current is ServerJob
                            ? copy.saveJob
                            : access.next,
                        style: style,
                        onPressed: stack.lastOrNull is ServerMore
                            ? back
                            : () => go(ServerStage.order[current.position + 1]),
                      ),
                    if (current is ServerReminders)
                      BaseStepActionsWidget(
                        primary: copy.activate,
                        style: style,
                        onPressed: enabled && groups.isEmpty ? null : setupDone,
                        secondary: member.later,
                        onSecondary: () {
                          enabled = false;
                          setupDone();
                        },
                      ),
                    if (current is ServerDetail)
                      BaseStepActionsWidget(
                        primary: copy.edit,
                        style: style,
                        onPressed: () => go(const ServerHours()),
                      ),
                    if (current is ServerHours)
                      BaseStepActionsWidget(
                        primary: copy.tips,
                        style: style,
                        onPressed: draft.minutes > 0 ? enterTips : null,
                      ),
                    if (current is ServerTips)
                      BaseStepActionsWidget(
                        primary: copy.review,
                        style: style,
                        onPressed: draft.net < 0
                            ? null
                            : () => go(const ServerReview()),
                      ),
                    if (current is ServerReview)
                      BaseStepActionsWidget(
                        primary: copy.save,
                        style: style,
                        onPressed: save,
                      ),
                    if (current is ServerSimulation)
                      BaseStepActionsWidget(
                        primary: copy.schedule,
                        style: style,
                        onPressed: extra == 0 ? null : addPlanned,
                      ),
                    if (current is ServerCompare)
                      BaseStepActionsWidget(
                        primary: copy.change,
                        style: style,
                        onPressed: changePeriod,
                      ),
                    if (current is ServerPayment)
                      BaseStepActionsWidget(
                        primary: checked ? copy.checked : copy.confirm,
                        style: style,
                        onPressed: () => setState(() => checked = !checked),
                      ),
                    if (current is ServerSchedule)
                      BaseStepActionsWidget(
                        primary: copy.add,
                        style: style,
                        onPressed: addSchedule,
                      ),
                    if (current is ServerSubscription)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 14),
                            JourneyTextWidget(
                              member.notices[annual ? 1 : 0],
                              14,
                              19,
                              muted: true,
                              center: true,
                              tracking: -.4,
                            ),
                            const SizedBox(height: 14),
                            MemberActionWidget(
                              member.subscribe[annual ? 1 : 0],
                              style: style,
                              onPressed: () => explain('ServerLife Premium'),
                            ),
                            GymLegalWidget(short: false, onExplain: explain),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  List<String> copyTabs(ServerCopy copy) => [
    for (final item in const [
      ServerCalendar(),
      ServerForecast(),
      ServerTotals(),
      ServerGoals(),
      ServerMore(),
    ])
      copy.entries[item.position],
  ];
}
