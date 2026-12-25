import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'ledger_widget.dart';
import 'forecast_summary_widget.dart';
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
      period = 1,
      filter = 0,
      goal = 540000,
      extra = 2,
      rate = 24000,
      remaining = 11,
      expenses = 0;
  PayReviews reviews = PayReviews.sample();
  PayPeriod get payPeriod => PayReviews.period(date, period);
  DateTime? paymentAnchor;
  bool editingSlip = false;
  bool pickingSchedule = false;
  late ReminderPreference? savedReminder = widget.initial is ServerMore
      ? const ReminderPreference.example()
      : null;
  ReminderPreference? pendingReminder;
  bool pickingReminder = false, deferredReminder = false;
  bool get editingReminder => stack.lastOrNull is ServerMore;
  ReminderPreference get reminderDraft =>
      pendingReminder ??
      savedReminder ??
      (editingReminder || deferredReminder
          ? const ReminderPreference.example(enabled: false)
          : const ReminderPreference.example());
  bool changingComparisonPeriod = false;
  final comparisonHeaderFocus = FocusNode();
  final comparisonFooterFocus = FocusNode(
    skipTraversal: true,
    canRequestFocus: false,
  );
  Set<int> fields = const {0, 1, 2, 3};
  Set<int>? pendingFields;
  int navigationGeneration = 0;
  bool editingShiftHours = false;
  Set<int> get selectedFields => pendingFields ?? fields;
  bool get hasIncomeSource => selectedFields.any((index) => index < 3);

  void confirmFields() {
    if (stage is! ServerFields || !hasIncomeSource) return;
    fields = Set.unmodifiable(selectedFields);
    pendingFields = null;
    if (stack.lastOrNull is ServerMore) {
      back();
    } else {
      go(const ServerJob());
    }
  }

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

  @override
  void dispose() {
    comparisonHeaderFocus.dispose();
    comparisonFooterFocus.dispose();
    super.dispose();
  }

  void go(ServerStage next) {
    if (stage == next) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (next is ServerPayment &&
        period == 2 &&
        date.day != DateTime(date.year, date.month + 1, 0).day) {
      paymentAnchor = date;
    }
    setState(() {
      final prior = stage is ServerMore && next is ServerReminders
          ? -1
          : stack.indexOf(next);
      stack = List.unmodifiable(
        prior < 0 ? [...stack, stage] : stack.take(prior),
      );
      stage = next;
      navigationGeneration++;
    });
  }

  void back() {
    if (stack.isEmpty) {
      widget.onExit();
      return;
    }
    setState(() {
      if (stage is ServerFields) pendingFields = null;
      if (stage is ServerReminders) pendingReminder = null;
      stage = stack.last;
      navigationGeneration++;
      if (stage is ServerDetail && original != null) draft = original!;
      stack = List.unmodifiable(stack.take(stack.length - 1));
    });
  }

  void root(ServerStage value) => setState(() {
    stage = value;
    navigationGeneration++;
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

  Future<String?> edit(
    String label,
    String value, {
    bool numeric = false,
    int? maximum,
    bool positive = false,
  }) => BaseAdaptiveSheetWidget.show<String>(
    context,
    preferredHeight: 296,
    child: InputDialogWidget(
      label: label,
      initial: value,
      numeric: numeric,
      sheet: true,
      maximum: maximum,
      positive: positive,
    ),
  );
  Future<int?> amount(String label, int value, {bool positive = false}) async {
    final text = await edit(
      label,
      (value / 100)
          .toStringAsFixed(2)
          .replaceAll('.', copy.portuguese ? ',' : '.'),
      numeric: true,
      positive: positive,
    );
    if (text == null) return null;
    return TipEntry(digits: text).cents;
  }

  Future<int?> time(int value) async {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      final selected = await BaseAdaptiveSheetWidget.show<DateTime>(
        context,
        preferredHeight: 352,
        child: ServicePickerWidget(
          initial: DateTime(2026, 1, 1, value ~/ 60, value % 60),
          time: true,
        ),
      );
      return selected == null ? null : selected.hour * 60 + selected.minute;
    }
    final next = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60),
    );
    return next == null ? null : next.hour * 60 + next.minute;
  }

  Future<void> editReminderTime(
    BuildContext origin,
    int generation,
    ReminderPreference initial,
  ) async {
    if (!initial.enabled || pickingReminder) return;
    final focus = FocusManager.instance.primaryFocus;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    pickingReminder = true;
    bool active() =>
        mounted &&
        origin.mounted &&
        stage is ServerReminders &&
        navigationGeneration == generation;
    try {
      final minute = await time(initial.minute);
      if (minute != null && active() && identical(initial, reminderDraft)) {
        setState(() => pendingReminder = initial.withTime(minute));
      }
    } finally {
      pickingReminder = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (active() &&
              !pickingReminder &&
              ModalRoute.of(origin)?.isCurrent == true &&
              focus?.context != null &&
              focus!.canRequestFocus) {
            focus.requestFocus();
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (gesture.value) {
        gesture.addListener(restore);
      } else {
        restore();
      }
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
        pendingFields = toggle(selectedFields, index);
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
      final value = await BaseOptionSheetWidget.show<int>(
        context,
        title: label,
        options: [
          for (final item in copy.cycle.indexed)
            (value: item.$1, label: item.$2),
        ],
        selected: next.cycle,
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

  void finishReminder({required bool save}) {
    if (save) {
      final selection = reminderDraft;
      if (!selection.canSave) return;
      savedReminder = selection.enabled
          ? selection
          : (savedReminder ?? const ReminderPreference.example()).withEnabled(
              false,
            );
    }
    if (!editingReminder) deferredReminder = !save && savedReminder == null;
    pendingReminder = null;
    if (editingReminder) {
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
    draft = Shift.newEntry(
      day: date,
      job: job,
      recordsHours: fields.contains(2),
    );
    entry = const TipEntry();
    go(const ServerHours());
  }

  void change(Shift value) => setState(() => draft = value);
  bool currentShiftPage(ServerStage source, int generation) =>
      mounted && stage == source && navigationGeneration == generation;

  Future<void> editShift(
    BuildContext origin,
    ServerStage source,
    int generation,
    int index,
  ) async {
    if (!origin.mounted ||
        !currentShiftPage(source, generation) ||
        editingShiftHours) {
      return;
    }
    if (index < 2) {
      await editJob(index, shift: true);
      return;
    }
    if (index == 6) {
      go(const ServerHours());
      return;
    }
    if (!draft.recordsHours && index <= 4) return;
    final initial = draft;
    final focus = FocusManager.instance.primaryFocus;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    editingShiftHours = true;
    try {
      if (index < 4) {
        final value = await time(index == 2 ? initial.start : initial.end);
        if (value == null ||
            !currentShiftPage(source, generation) ||
            draft != initial) {
          return;
        }
        change(
          index == 2
              ? initial.change(start: value)
              : initial.change(end: value),
        );
        return;
      }
      final text = await edit(
        index == 4 ? copy.pause : copy.fields.last,
        '${index == 4 ? initial.pause : initial.distance}',
        numeric: true,
        maximum: index == 4 ? 1439 : 999999,
      );
      final value = int.tryParse(text ?? '');
      if (value == null ||
          !currentShiftPage(source, generation) ||
          draft != initial) {
        return;
      }
      change(
        index == 4
            ? initial.change(pause: value)
            : initial.change(distance: value),
      );
    } finally {
      editingShiftHours = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!origin.mounted ||
              !currentShiftPage(source, generation) ||
              editingShiftHours ||
              ModalRoute.of(origin)?.isCurrent != true) {
            return;
          }
          if (focus?.context != null && focus!.canRequestFocus) {
            focus.requestFocus();
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (gesture.value) {
        gesture.addListener(restore);
      } else {
        restore();
      }
    }
  }

  void enterTips() {
    if (stage is! ServerHours || !draft.validTime) return;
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
    if (stage is! ServerReview || !draft.canSave) return;
    reviews = reviews.revise(
      book.items.contains(original) ? original : null,
      draft,
    );
    book = book.save(draft, replacing: original);
    if (original != null) {
      schedule = schedule.filter((item) => item != original);
    }
    date = draft.day;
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
          : DateTime(
              date.year,
              date.month,
              date.day + direction * (period == 0 ? 7 : 14),
            );
    });
  }

  Future<void> editGoal() async {
    final next = await amount(copy.goal, goal, positive: true);
    if (mounted && next != null && next > 0) setState(() => goal = next);
  }

  void movePayment(int direction) {
    navigationGeneration++;
    if (period != 2) {
      movePeriod(direction);
      return;
    }
    final anchor = paymentAnchor ?? date;
    final end = DateTime(date.year, date.month + direction + 1, 0);
    setState(() {
      date = end.year == anchor.year && end.month == anchor.month
          ? anchor
          : end;
    });
  }

  Future<void> editSlip(PayPeriod key, int generation) async {
    if (editingSlip) return;
    editingSlip = true;
    final cents = reviews[key]?.cents;
    final focus = FocusManager.instance.primaryFocus;
    bool active() =>
        mounted &&
        stage is ServerPayment &&
        navigationGeneration == generation &&
        key == payPeriod;
    try {
      final input = await edit(
        copy.payslip,
        cents == null
            ? ''
            : (cents / 100)
                  .toStringAsFixed(2)
                  .replaceAll('.', copy.portuguese ? ',' : '.'),
        numeric: true,
      );
      if (input != null && active()) {
        setState(
          () => reviews = reviews.enter(key, TipEntry(digits: input).cents),
        );
      }
    } finally {
      editingSlip = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (active() &&
            !editingSlip &&
            focus != null &&
            focus.context?.mounted == true &&
            focus.canRequestFocus) {
          focus.requestFocus();
        }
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
          day: DateUtils.addDaysToDate(
            schedule.items.firstOrNull?.day ?? date,
            1,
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

  Future<void> addSchedule(BuildContext origin, int generation) async {
    bool active() =>
        mounted &&
        origin.mounted &&
        stage is ServerSchedule &&
        navigationGeneration == generation;
    if (!active() || pickingSchedule) return;
    final focus = FocusManager.instance.primaryFocus;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    pickingSchedule = true;
    try {
      final day = Theme.of(origin).platform == TargetPlatform.iOS
          ? await BaseAdaptiveSheetWidget.show<DateTime>(
              origin,
              preferredHeight: 352,
              child: ServicePickerWidget(initial: date, time: false),
            )
          : await showDatePicker(
              context: origin,
              initialDate: date,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
      if (active() && day != null) {
        setState(
          () => schedule = schedule.save(
            Shift(
              day: DateUtils.dateOnly(day),
              job: job,
              cash: 0,
              card: 0,
              share: 0,
            ),
          ),
        );
      }
    } finally {
      pickingSchedule = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (active() &&
              !pickingSchedule &&
              ModalRoute.of(origin)?.isCurrent == true &&
              focus?.context != null &&
              focus!.canRequestFocus) {
            focus.requestFocus();
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (gesture.value) {
        gesture.addListener(restore);
      } else {
        restore();
      }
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
      final text = await edit(
        copy.shifts,
        '$remaining',
        numeric: true,
        maximum: 31,
      );
      final value = int.tryParse(text ?? '');
      if (mounted && value != null && value <= 31) {
        setState(() => remaining = value);
      }
      return;
    }

    final next = await BaseOptionSheetWidget.show<ServerStage>(
      context,
      title: copy.change,
      options: [for (final item in choices) (value: item, label: title(item))],
    );
    if (next != null && mounted) go(next);
  }

  Future<void> changePeriod({bool header = false}) async {
    if (stage is! ServerCompare || changingComparisonPeriod) return;
    changingComparisonPeriod = true;
    final origin = context;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    try {
      final next = await BaseOptionSheetWidget.show<int>(
        origin,
        title: copy.change,
        options: [
          for (final item in copy.periods.indexed)
            (value: item.$1, label: item.$2),
        ],
        selected: period,
      );
      if (mounted && next != null && stage is ServerCompare) {
        setState(() => period = next);
      }
    } finally {
      changingComparisonPeriod = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !origin.mounted ||
              stage is! ServerCompare ||
              changingComparisonPeriod ||
              ModalRoute.of(origin)?.isCurrent != true) {
            return;
          }
          if (header) {
            comparisonHeaderFocus.requestFocus();
          } else {
            comparisonFooterFocus.traversalDescendants.firstOrNull
                ?.requestFocus();
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (gesture.value) {
        gesture.addListener(restore);
      } else {
        restore();
      }
    }
  }

  @override
  Widget build(BuildContext context) => BaseFlowWidget<ServerStage>(
    steps: List.unmodifiable([...stack, stage]),
    onBack: back,
    builder: (context, current) {
      final theme = BaseThemeWidget.of(context),
          member = MemberCopy.of(context),
          access = HevyCopy.of(context),
          training = StrongCopy.of(context);
      final generation = navigationGeneration;
      bool currentEntry() =>
          context.mounted &&
          currentShiftPage(current, generation) &&
          !editingShiftHours;
      final reminder = reminderDraft;
      bool currentReminder() =>
          current is ServerReminders &&
          currentEntry() &&
          !pickingReminder &&
          ModalRoute.of(context)?.isCurrent == true &&
          identical(reminder, reminderDraft);
      void dismissReminder() {
        if (currentReminder()) finishReminder(save: false);
      }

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
          current is ServerWelcome ||
          (tab != null && current is! ServerAverages);
      final setup =
          current is ServerProfile ||
          current is ServerFields ||
          current is ServerJob;
      final heading = switch (current) {
        ServerWelcome() || ServerAccount() || ServerCalendar() => 'ServerLife',
        ServerDetail()
            when schedule.spansYears && schedule.items.contains(original) =>
          copy.fullDate(draft.day),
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

      final paymentPeriod = payPeriod;
      final snapshot = reviews;
      final review = snapshot[paymentPeriod];
      final checked = review?.checked ?? false;
      bool currentPayment() =>
          current is ServerPayment &&
          currentEntry() &&
          !editingSlip &&
          paymentPeriod == payPeriod &&
          identical(snapshot, reviews);
      void changeSlip() {
        if (currentPayment()) editSlip(paymentPeriod, generation);
      }

      if (current is ServerBenefits || current is ServerComparison) {
        return GymSubscriptionWidget(
          fixedBars: true,
          benefitLayout: current is ServerBenefits
              ? const (
                  centerArtwork: IncomeGoalTargetWidget(),
                  headingGap: 9.0,
                  minimumRowHeight: 43.0,
                  emphasizeLabels: false,
                )
              : null,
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
        );
      }
      final ledgerTheme =
          current is ServerReview ||
              current is ServerTips ||
              current is ServerForecast
          ? LedgerPalette.theme(theme)
          : null;
      final scaffold = BaseScaffoldWidget(
        minimum: EdgeInsets.fromLTRB(
          20,
          47,
          20,
          tab != null
              ? 0
              : secondary
              ? 15
              : current is ServerSubscription
              ? 12
              : 32,
        ),
        bottomNavigationBar: tab == null
            ? null
            : current is ServerForecast
            ? ForecastTabsWidget(titles: copyTabs(copy), onSelect: go)
            : TrainingTabsWidget(
                index: tab,
                horizontalWeights: true,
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

        header: BaseActionBarWidget(
          children: [
            if (current is ServerSubscription)
              const SizedBox(
                width: 48,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GymIconWidget(Icons.star, size: 30),
                ),
              )
            else if (current is ServerReview || current is ServerTips)
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                padding: EdgeInsets.zero,
                alignment: AlignmentDirectional.centerStart,
                onPressed: back,
                icon: const BaseIconWidget(BaseIconData.back, size: 36),
              )
            else if (!large)
              BackButton(
                onPressed: current is ServerReminders
                    ? () {
                        if (currentReminder()) back();
                      }
                    : back,
              ),
            if (setup) ...[
              Expanded(
                child: LinearProgressIndicator(
                  value: current.position / 3,
                  minHeight: 5,
                  backgroundColor: theme.colors.backgroundTertiary,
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
              if (ledgerTheme != null)
                Expanded(
                  child: Text(
                    heading,
                    textAlign: large ? TextAlign.start : TextAlign.center,
                    style: LedgerPalette.type(
                      large ? 28 : 19,
                      weight: FontWeight.w800,
                      color: ledgerTheme.colors.contentPrimary,
                    ),
                  ),
                )
              else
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
                ServerReminders() when editingReminder => const SizedBox.square(
                  dimension: 48,
                ),
                ServerAccount() || ServerReminders() => TextButton(
                  onPressed: current is ServerAccount
                      ? () {
                          if (currentEntry()) go(const ServerReminders());
                        }
                      : dismissReminder,
                  child: JourneyTextWidget(access.skip, 15, 21, muted: true),
                ),
                ServerCalendar() || ServerShifts() => IconButton(
                  tooltip: copy.add,
                  onPressed: create,
                  alignment: AlignmentDirectional.centerEnd,
                  padding: EdgeInsets.zero,
                  color: theme.colors.contentPrimary,
                  icon: const Icon(Icons.add),
                ),
                ServerSchedule() => IconButton(
                  tooltip: copy.add,
                  onPressed: () => addSchedule(context, generation),
                  alignment: AlignmentDirectional.centerEnd,
                  padding: EdgeInsets.zero,
                  color: theme.colors.contentPrimary,
                  icon: const Icon(Icons.add),
                ),
                ServerGoals() => IconButton(
                  tooltip: copy.goal,
                  onPressed: editGoal,
                  alignment: AlignmentDirectional.centerEnd,
                  padding: EdgeInsets.zero,
                  color: theme.colors.contentPrimary,
                  icon: const Icon(Icons.add),
                ),
                ServerDetail() || ServerPayment() => IconButton(
                  tooltip: member.edit,
                  onPressed: current is ServerDetail
                      ? () => go(const ServerHours())
                      : changeSlip,
                  alignment: AlignmentDirectional.centerEnd,
                  padding: EdgeInsets.zero,
                  color: theme.colors.contentPrimary,
                  icon: const Icon(Icons.edit_outlined),
                ),
                ServerTotals() ||
                ServerMore() ||
                ServerForecast() ||
                ServerAverages() ||
                ServerCompare() => IconButton(
                  tooltip: copy.change,
                  onPressed: current is ServerCompare
                      ? () => changePeriod(header: true)
                      : options,
                  focusNode: current is ServerCompare
                      ? comparisonHeaderFocus
                      : null,
                  alignment: AlignmentDirectional.centerEnd,
                  padding: EdgeInsets.zero,
                  icon: const GymAdjustmentsWidget(),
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

        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                fields: current is ServerFields ? selectedFields : fields,
                reminder: reminder,
                choose: (index) {
                  if (currentReminder()) {
                    setState(
                      () => pendingReminder = reminder.toggleGroup(index),
                    );
                  } else if (current is! ServerReminders && currentEntry()) {
                    choose(index);
                  }
                },
                connect: connect,
                setTime: () {
                  if (currentReminder()) {
                    editReminderTime(context, generation, reminder);
                  }
                },
                toggle: () {
                  if (!currentReminder()) return;
                  setState(
                    () => pendingReminder = reminder.withEnabled(
                      !reminder.enabled,
                    ),
                  );
                },
              ),
              ServerCalendar() => ServiceCalendarWidget(
                book: month,
                date: date,
                onSelect: (value) => setState(() => date = value),
                change: moveMonth,
                list: () => go(const ServerShifts()),
                open: (item) {
                  if (currentEntry()) open(item);
                },
                create: () {
                  if (currentEntry()) create();
                },
                style: style,
              ),
              ServerDetail() ||
              ServerHours() ||
              ServerTips() ||
              ServerReview() => ShiftEntryWidget(
                stage: current,
                shift: current is ServerDetail ? original ?? draft : draft,
                fields: fields,
                entry: entry,
                select: (field) {
                  if (currentEntry()) {
                    setState(() => entry = TipEntry(field: field));
                  }
                },
                press: (key) {
                  if (currentEntry()) press(key);
                },
                edit: (index) => editShift(context, current, generation, index),
                change: (value) {
                  if (currentEntry()) change(value);
                },
                note: draft.note.isEmpty ? copy.note : draft.note,
                editNote: () async {
                  final value = await edit(copy.note, draft.note);
                  if (mounted && value != null) {
                    setState(() {
                      final updated = draft.change(note: value);
                      if (book.items.contains(original)) {
                        book = book.save(updated, replacing: original);
                        original = updated;
                      } else if (schedule.items.contains(original)) {
                        schedule = schedule.save(updated, replacing: original);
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
                edit: current is ServerSimulation ? editRate : editGoal,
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
                changePeriod: (value) => setState(() => period = value),
                changeFilter: (value) => setState(() => filter = value),
                open: open,
                select: go,
                navigate: current is ServerPayment
                    ? (direction) {
                        if (currentPayment()) movePayment(direction);
                      }
                    : movePeriod,
                slip: review?.cents,
                editSlip: changeSlip,
              ),
              ServerMore() || ServerSchedule() => OrganizationWidget(
                schedule: current is ServerSchedule,
                job: job,
                reminder: savedReminder,
                checked: checked,
                items: schedule,
                select: go,
                edit: () async {
                  final value = await amount(copy.expenses, expenses);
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

        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (current is ServerWelcome)
              BaseStepActionsWidget(
                fixed: true,
                primary: training.start,
                style: style,
                onPressed: () => go(const ServerProfile()),
                secondary: training.existing,
                onSecondary: () => go(const ServerAccount()),
              ),
            if (setup)
              BaseStepActionsWidget(
                fixed: true,
                primary: current is ServerJob ? copy.saveJob : access.next,
                style: style,
                onPressed: current is ServerFields
                    ? (hasIncomeSource
                          ? () {
                              if (currentEntry()) confirmFields();
                            }
                          : null)
                    : stack.lastOrNull is ServerMore
                    ? back
                    : () => go(ServerStage.order[current.position + 1]),
              ),
            if (current is ServerReminders)
              BaseStepActionsWidget(
                fixed: true,
                primary: !reminder.enabled && savedReminder?.enabled == true
                    ? copy.turnOff
                    : editingReminder || !reminder.enabled
                    ? copy.savePreference
                    : copy.activate,
                style: style,
                onPressed: reminder.canSave
                    ? () {
                        if (currentReminder()) finishReminder(save: true);
                      }
                    : null,
                secondary: editingReminder
                    ? MaterialLocalizations.of(context).cancelButtonLabel
                    : member.later,
                onSecondary: dismissReminder,
              ),
            if (current is ServerDetail)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.edit,
                style: style,
                onPressed: () {
                  if (currentEntry()) go(const ServerHours());
                },
              ),
            if (current is ServerHours)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.tips,
                style: style,
                onPressed: draft.validTime
                    ? () {
                        if (currentEntry()) enterTips();
                      }
                    : null,
              ),
            if (current is ServerTips)
              LedgerActionWidget(
                copy.review,
                onPressed: !draft.canSave
                    ? null
                    : () {
                        if (currentEntry() && draft.canSave) {
                          go(const ServerReview());
                        }
                      },
              ),
            if (current is ServerReview)
              LedgerActionWidget(
                copy.save,
                save: true,
                onPressed: draft.canSave
                    ? () {
                        if (currentEntry()) save();
                      }
                    : null,
              ),
            if (current is ServerSimulation)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.schedule,
                style: style,
                onPressed: extra == 0 ? null : addPlanned,
              ),
            if (current is ServerCompare)
              Focus(
                focusNode: comparisonFooterFocus,
                child: BaseStepActionsWidget(
                  fixed: true,
                  primary: copy.change,
                  style: style,
                  onPressed: changePeriod,
                ),
              ),
            if (current is ServerPayment)
              BaseStepActionsWidget(
                fixed: true,
                primary: checked ? copy.checked : copy.confirm,
                style: style,
                onPressed: checked || review == null || !range.hasCompleteHours
                    ? null
                    : () {
                        if (currentPayment()) {
                          setState(
                            () =>
                                reviews = reviews.confirm(paymentPeriod, book),
                          );
                        }
                      },
              ),
            if (current is ServerSchedule)
              BaseStepActionsWidget(
                fixed: true,
                primary: copy.add,
                style: style,
                onPressed: () => addSchedule(context, generation),
              ),
            if (current is ServerSubscription)
              Column(
                mainAxisSize: MainAxisSize.min,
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
          ],
        ),
      );
      if (ledgerTheme != null) {
        return BaseThemeWidget(data: ledgerTheme, child: scaffold);
      }
      return scaffold;
    },
  );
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
