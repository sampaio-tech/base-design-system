import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import 'gym_copy.dart';
import 'gym_media_widget.dart';
import 'gym_plan_widget.dart';

typedef GymPhotos = ({
  ImageProvider<Object>? welcome,
  ImageProvider<Object>? plan,
});
typedef GymSlot = ({int day, TimeOfDay time});

final class GymFlowWidget extends StatefulWidget {
  const GymFlowWidget({
    super.key,
    required this.initial,
    required this.onExit,
    this.photos,
  }) : assert(initial >= 0 && initial < 9);
  final int initial;
  final VoidCallback onExit;
  final GymPhotos? photos;
  @override
  State<GymFlowWidget> createState() => _GymFlowWidgetState();
}

final class _GymFlowWidgetState extends State<GymFlowWidget> {
  late int page = widget.initial;
  List<Set<int>> answers = const [
    {0},
    {0, 1},
    {0, 1},
    {1},
    {0},
  ];
  bool cardio = true, reminder = true, report = false;
  int duration = 45;
  List<GymSlot> slots = const [
    (day: 0, time: TimeOfDay(hour: 18, minute: 0)),
    (day: 2, time: TimeOfDay(hour: 18, minute: 0)),
    (day: 4, time: TimeOfDay(hour: 18, minute: 0)),
  ];
  void go(int next) => setState(() => page = next);
  void back() {
    if (page == 0) {
      widget.onExit();
    } else {
      go(page - 1);
    }
  }

  void select(int index) {
    final current = answers[page - 1];
    final updated = page == 2 || page == 3
        ? (current.contains(index)
              ? ({...current}..remove(index))
              : {...current, index})
        : {index};
    setState(
      () => answers = List.unmodifiable(
        [...answers]..[page - 1] = Set<int>.unmodifiable(updated),
      ),
    );
  }

  Future<void> editSlot(int index) async {
    final updated = await showModalBottomSheet<GymSlot>(
      context: context,
      isScrollControlled: true,
      builder: (context) => GymScheduleEditorWidget(
        slot: slots[index],
        excluded: {
          for (final (position, slot) in slots.indexed)
            if (position != index) slot.day,
        },
      ),
    );
    if (updated != null && mounted) {
      setState(() => slots = List.unmodifiable([...slots]..[index] = updated));
    }
  }

  Future<void> notice(String title, {String? message}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message ?? GymCopy.of(context).demo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    final theme = BaseThemeWidget.of(context);
    final padding = MediaQuery.paddingOf(context);
    final welcome = page == 0;
    final choices = page >= 1 && page <= 5;
    final title = copy.questions[page];
    final valid = page != 3 || answers[2].isNotEmpty;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, result) {
        if (!popped) back();
      },
      child: Scaffold(
        backgroundColor: theme.colors.backgroundPrimary,
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            padding.top.clamp(welcome || page >= 7 ? 47 : 42, double.infinity),
            20,
            padding.bottom.clamp(welcome ? 16 : 32, double.infinity),
          ),
          child: CustomScrollView(
            key: ValueKey(page),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (welcome) ...[
                      Row(
                        children: [
                          const Expanded(
                            child: JourneyTextWidget(
                              'Gym WP',
                              26,
                              32,
                              bold: true,
                              tracking: -.85,
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: AlignmentDirectional.centerEnd,
                            ),
                            onPressed: () => notice(copy.login),
                            child: JourneyTextWidget(copy.login, 15, 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      GymMediaWidget(
                        photo: widget.photos?.welcome,
                        welcome: true,
                      ),
                      const SizedBox(height: 15),
                    ] else if (page <= 6) ...[
                      BaseStepHeaderWidget(
                        page: page,
                        count: 6,
                        label: '$page ${copy.progress} 6',
                        onPrevious: back,
                      ),
                      const SizedBox(height: 21),
                    ] else ...[
                      Row(
                        children: [
                          BackButton(onPressed: back),
                          Expanded(
                            child: JourneyTextWidget(
                              page == 7 ? copy.plan : copy.reminders,
                              20,
                              28,
                              bold: true,
                              center: true,
                              tracking: -.6,
                            ),
                          ),
                          if (page == 7)
                            IconButton(
                              tooltip: copy.edit,
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => go(1),
                            )
                          else
                            TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: widget.onExit,
                              child: JourneyTextWidget(copy.skip, 15, 20),
                            ),
                        ],
                      ),
                      SizedBox(height: page == 7 ? 20 : 17),
                      if (page == 8) ...[
                        GymReminderBannerWidget(
                          time: clockTime(slots.first.time, advance: 15),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ],
                    if (page != 7)
                      JourneyTextWidget(
                        title,
                        33,
                        36,
                        bold: true,
                        tracking: -1.65,
                      ),
                    if (page <= 6) ...[
                      const SizedBox(height: 12),
                      JourneyTextWidget(
                        copy.hints[page],
                        16,
                        23,
                        muted: true,
                        tracking: -.3,
                      ),
                      const SizedBox(height: 27),
                    ],
                    if (choices)
                      GymChoicesWidget(
                        page: page,
                        selected: answers[page - 1],
                        onSelect: select,
                        cardio: cardio,
                        onCardio: (value) => setState(() => cardio = value),
                      ),
                    if (page == 6)
                      GymScheduleWidget(
                        slots: slots,
                        duration: duration,
                        onEdit: editSlot,
                        onDuration: (value) => setState(() => duration = value),
                      ),
                    if (page == 7)
                      GymSummaryWidget(
                        slots: slots,
                        duration: duration,
                        goal: answers.first.single,
                        location: answers.last.single,
                        muscles: answers[2],
                        cardio: cardio,
                        photo: widget.photos?.plan,
                        onDetails: (index) => notice(
                          copy.workouts[index],
                          message:
                              '${index == 2 && !cardio ? copy.options[0][1] : copy.details[index]} · $duration min · ${slots[index].time.format(context)}',
                        ),
                      ),
                    if (page == 8)
                      GymRemindersWidget(
                        slots: slots,
                        reminder: reminder,
                        report: report,
                        onReminder: (value) => setState(() => reminder = value),
                        onReport: (value) => setState(() => report = value),
                        onHealth: () => notice(copy.health),
                      ),
                  ],
                ),
              ),
              BaseStepActionsWidget(
                primary: copy.action(page),
                onPressed: !valid
                    ? null
                    : () async {
                        if (page < 8) {
                          go(page + 1);
                          return;
                        }
                        await notice(copy.saved);
                        if (mounted) go(7);
                      },
                secondary: welcome ? copy.explore : null,
                onSecondary: () => go(7),
                style: TextStyle(
                  fontFamily: theme.typography.familyFor(
                    BaseTextRole.labelLarge,
                  ),
                  fontFamilyFallback: const ['Inter'],
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  letterSpacing: -.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class GymChoicesWidget extends StatelessWidget {
  const GymChoicesWidget({
    super.key,
    required this.page,
    required this.selected,
    required this.onSelect,
    required this.cardio,
    required this.onCardio,
  });
  final int page;
  final Set<int> selected;
  final ValueChanged<int> onSelect;
  final bool cardio;
  final ValueChanged<bool> onCardio;
  static const icons = [
    [
      Icons.fitness_center,
      Icons.bolt,
      Icons.monitor_heart,
      Icons.track_changes,
    ],
    [Icons.schedule, Icons.description, Icons.bar_chart, Icons.favorite],
    [
      Icons.fitness_center,
      Icons.monitor_heart,
      Icons.bolt,
      Icons.directions_run,
      Icons.track_changes,
    ],
    [Icons.star, Icons.fitness_center, Icons.local_fire_department],
    [Icons.fitness_center, Icons.bolt, Icons.favorite],
  ];
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    return Column(
      children: [
        for (final (index, label) in copy.options[page - 1].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BaseChoiceTileWidget(
              key: ValueKey('choice-$index'),
              title: JourneyTextWidget(label, 16, 23, tracking: -.27),
              leading: GymIconWidget(icons[page - 1][index]),
              selected: selected.contains(index),
              multiple: page == 2 || page == 3,
              onTap: () => onSelect(index),
              detail: page == 4
                  ? JourneyTextWidget(
                      copy.experience[index],
                      14,
                      20,
                      muted: true,
                      tracking: -.31,
                    )
                  : null,
            ),
          ),
        if (page == 5)
          GymLineWidget(
            icon: Icons.directions_run,
            title: copy.cardio,
            detail: copy.weekly,
            trailing: GymToggleWidget(
              value: cardio,
              label: copy.cardio,
              onChanged: onCardio,
            ),
          ),
      ],
    );
  }
}
