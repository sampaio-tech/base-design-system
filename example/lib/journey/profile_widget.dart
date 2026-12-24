import 'fonts.dart';
import 'nutrition_icon_widget.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'copy.dart';
import 'journey_widget.dart';
import 'meal_widget.dart';

final class ProfileWidget extends StatefulWidget {
  const ProfileWidget({
    super.key,
    required this.onPrevious,
    required this.onComplete,
    required this.name,
    required this.username,
    this.initial = 4,
  });
  final int initial;
  final String name, username;
  final VoidCallback onPrevious, onComplete;
  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

final class _ProfileWidgetState extends State<ProfileWidget> {
  late int page = widget.initial;
  bool reviewing = false;
  int gender = 1, goal = 1, activity = 2, method = 0;
  int day = 12, month = 6, year = 1996, height = 175, weight = 70;
  bool metric = true;
  Set<int> selected = const {0, 1};
  String? portion, nutrients, displayName, handle;
  void previous() {
    if (page == 4 && !reviewing) {
      widget.onPrevious();
      return;
    }
    setState(() {
      page = reviewing ? 10 : page - 1;
      reviewing = false;
    });
  }

  void next() {
    if (page == 12) {
      widget.onComplete();
      return;
    }
    setState(() {
      page = reviewing ? 10 : page + 1;
      reviewing = false;
    });
  }

  void edit(int target) => setState(() {
    reviewing = true;
    page = target;
  });
  Future<void> revise(
    String title,
    String value,
    ValueChanged<String> save,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => RevisionWidget(title: title, value: value),
    );
    if (mounted && result != null && result.trim().isNotEmpty) {
      setState(() => save(result.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final name = displayName ?? widget.name;
    final username = handle ?? widget.username;
    final (section, title, detail) = switch (page) {
      4 => (copy.profile, copy.birth, copy.birthDetail),
      5 => (copy.profile, copy.gender, copy.genderDetail),
      6 => (copy.preferences, copy.goalTitle, copy.goalDetail),
      7 => (copy.routine, copy.activity, copy.activityDetail),
      8 => (copy.measure, copy.measureTitle, copy.measureDetail),
      9 => (copy.preferences, copy.tracking, copy.trackingDetail),
      10 => (copy.yourProfile, '${copy.review}, $name?', copy.reviewDetail),
      11 => (copy.diary, copy.log, copy.logDetail),
      _ => (copy.breakfast, copy.record, copy.recordDetail),
    };
    final options = switch (page) {
      5 => copy.genderOptions,
      6 => copy.goals,
      7 => copy.levels,
      11 => copy.methods,
      _ => '',
    };
    final hints = switch (page) {
      7 => copy.examples,
      11 => copy.methodHints,
      _ => '',
    };
    final chosen = switch (page) {
      5 => gender,
      6 => goal,
      7 => activity,
      _ => method,
    };
    final icons = switch (page) {
      5 => [Icons.favorite, Icons.favorite, Icons.star, Icons.description],
      6 => [Icons.local_fire_department, Icons.track_changes, Icons.bolt],
      7 => [
        Icons.description,
        Icons.directions_run,
        Icons.monitor_heart,
        Icons.bolt,
      ],
      _ => [Icons.description, Icons.camera_alt, Icons.mic],
    };
    final tracked = copy.metrics.split(';');
    final portionText = portion ?? '170 g';
    final nutrientText = nutrients ?? copy.nutrients;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) previous();
      },
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            MediaQuery.paddingOf(context).top.clamp(44, double.infinity),
            20,
            page == 11 ? 26 : 38,
          ),
          child: CustomScrollView(
            key: ValueKey(page),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SetupProgressWidget(page: page, onPrevious: previous),
                    const SizedBox(height: 8),
                    JourneyTextWidget(section, 14, 20, muted: true),
                    const SizedBox(height: 19),
                    JourneyTextWidget(title, 32, 36, bold: true),
                    const SizedBox(height: 12),
                    JourneyTextWidget(detail, 16, 23, muted: true),
                    const SizedBox(height: 25),
                    if (page == 4) ...[
                      const SizedBox(height: 6),
                      BaseWheelGroupWidget(
                        children: [
                          Expanded(
                            flex: 3,
                            child: BaseValueWheelWidget(
                              style: wheelStyle(context),
                              key: ValueKey((month, year)),
                              start: 1,
                              end: DateUtils.getDaysInMonth(year, month),
                              value: day,
                              onChange: (value) => day = value,
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: BaseValueWheelWidget(
                              style: wheelStyle(context),
                              start: 1,
                              end: 12,
                              value: month,
                              label: (value) {
                                final label = MaterialLocalizations.of(context)
                                    .formatMonthYear(DateTime(2000, value))
                                    .split(' ')
                                    .first;
                                return label[0].toUpperCase() +
                                    label.substring(1);
                              },
                              onChange: (value) => setState(() {
                                month = value;
                                day = day.clamp(
                                  1,
                                  DateUtils.getDaysInMonth(year, month),
                                );
                              }),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: BaseValueWheelWidget(
                              style: wheelStyle(context),
                              start: 1900,
                              end: DateTime.now().year,
                              value: year,
                              onChange: (value) => setState(() {
                                year = value;
                                day = day.clamp(
                                  1,
                                  DateUtils.getDaysInMonth(year, month),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (options.isNotEmpty)
                      for (final (index, label)
                          in options.split(';').indexed) ...[
                        OptionWidget(
                          title: label,
                          detail: hints.isEmpty
                              ? null
                              : hints.split(';')[index],
                          icon: icons[index],
                          selected: chosen == index,
                          onTap: () => setState(() {
                            switch (page) {
                              case 5:
                                gender = index;
                              case 6:
                                goal = index;
                              case 7:
                                activity = index;
                              case 11:
                                method = index;
                            }
                          }),
                        ),
                        const SizedBox(height: 10),
                      ],
                    if (page == 6)
                      ProfileNoteWidget(
                        text: copy.goalNote,
                        icon: Icons.track_changes,
                      ),
                    if (page == 8) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: colors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Row(
                          children: [
                            for (final useMetric in [true, false])
                              Expanded(
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    backgroundColor: useMetric == metric
                                        ? colors.contentPrimary
                                        : colors.backgroundSecondary,
                                    foregroundColor: useMetric == metric
                                        ? colors.contentInverse
                                        : colors.contentPrimary,
                                  ),
                                  onPressed: () =>
                                      setState(() => metric = useMetric),
                                  child: Text(
                                    useMetric ? copy.metric : 'Imperial',
                                    style: const TextStyle(
                                      fontFamily: 'UberMoveText-Medium',
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      BaseWheelGroupWidget(
                        children: [
                          Expanded(
                            child: BaseValueWheelWidget(
                              style: wheelStyle(context),
                              start: 60,
                              end: 250,
                              value: height,
                              label: (v) => metric
                                  ? '$v cm'
                                  : '${(v / 2.54).toStringAsFixed(1)} in',
                              onChange: (value) => height = value,
                            ),
                          ),
                          Expanded(
                            child: BaseValueWheelWidget(
                              style: wheelStyle(context),
                              start: 20,
                              end: 350,
                              value: weight,
                              label: (v) => metric
                                  ? '$v kg'
                                  : '${(v * 2.20462).toStringAsFixed(1)} lb',
                              onChange: (value) => weight = value,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (page == 9) ...[
                      for (final (index, label) in tracked.indexed)
                        ProfileLineWidget(
                          icon: [
                            Icons.local_fire_department,
                            Icons.donut_small,
                            Icons.water_drop,
                            Icons.track_changes,
                          ][index],
                          title: label,
                          detail: copy.metricHints.split(';')[index],
                          active: selected.contains(index),
                          onTap: () => setState(
                            () => selected = selected.contains(index)
                                ? ({...selected}..remove(index))
                                : {...selected, index},
                          ),
                        ),
                      ProfileNoteWidget(
                        text: copy.metricNote,
                        icon: Icons.bar_chart,
                      ),
                    ],
                    if (page == 10) ...[
                      ProfileLineWidget(
                        icon: Icons.description,
                        title: name,
                        detail: username,
                        onTap: () => revise(
                          copy.profile,
                          name,
                          (value) => displayName = value,
                        ),
                      ),
                      ProfileLineWidget(
                        icon: Icons.track_changes,
                        title: copy.goal,
                        detail: copy.goals.split(';')[goal],
                        onTap: () => edit(6),
                      ),
                      ProfileLineWidget(
                        icon: Icons.directions_run,
                        title: copy.activityLabel,
                        detail: activity == 2
                            ? copy.moderate
                            : copy.levels.split(';')[activity],
                        onTap: () => edit(7),
                      ),
                      ProfileLineWidget(
                        icon: Icons.monitor_heart,
                        title: copy.measure,
                        detail: '$height cm · $weight kg',
                        onTap: () => edit(8),
                      ),
                      ProfileLineWidget(
                        icon: Icons.donut_small,
                        title: copy.summary,
                        detail:
                            selected.length == 2 && selected.containsAll([0, 1])
                            ? copy.calories
                            : selected.map((i) => tracked[i]).join(', '),
                        onTap: () => edit(9),
                      ),
                    ],
                    if (page == 12) ...[
                      const MealWidget(compact: false, yogurt: true),
                      const SizedBox(height: 26),
                      ProfileLineWidget(
                        icon: Icons.local_drink,
                        title: copy.yogurt,
                        detail: portionText,
                        onTap: () => revise(
                          copy.yogurt,
                          portionText,
                          (value) => portion = value,
                        ),
                      ),
                      ProfileLineWidget(
                        icon: Icons.donut_small,
                        title: tracked[1],
                        detail: nutrientText,
                        onTap: () => revise(
                          tracked[1],
                          nutrientText,
                          (value) => nutrients = value,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              BaseStepActionsWidget(
                style: primaryActionStyle(
                  context,
                  const TextStyle(
                    fontFamily: 'UberMoveText-Medium',
                    fontFamilyFallback: ['Inter'],
                    fontSize: 18,
                  ),
                ),
                secondaryStyle: TextStyle(
                  fontFamily: 'UberMoveText-Medium',
                  fontSize: 15,
                  decoration: TextDecoration.underline,
                  color: colors.contentPrimary,
                ),
                primary: switch (page) {
                  10 => copy.create,
                  11 => copy.add,
                  12 => copy.save,
                  _ => copy.next,
                },
                onPressed: next,
                secondary: page == 11 ? copy.explore : null,
                onSecondary: widget.onComplete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class RevisionWidget extends StatefulWidget {
  const RevisionWidget({super.key, required this.title, required this.value});
  final String title, value;
  @override
  State<RevisionWidget> createState() => _RevisionWidgetState();
}

final class _RevisionWidgetState extends State<RevisionWidget> {
  late String value = widget.value;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextFormField(
      initialValue: value,
      autofocus: true,
      onChanged: (text) => value = text,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, value),
        child: const Text('OK'),
      ),
    ],
  );
}

final class ProfileIconWidget extends StatelessWidget {
  const ProfileIconWidget(this.icon, {super.key, this.size = 32});
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) {
    if (icon == Icons.description ||
        icon == Icons.donut_small ||
        icon == Icons.camera_alt ||
        icon == Icons.mic ||
        icon == Icons.bar_chart) {
      return FeatureIconWidget(
        [
          Icons.description,
          Icons.donut_small,
          Icons.camera_alt,
          Icons.mic,
          Icons.bar_chart,
        ].indexOf(icon),
        size: size,
      );
    }
    if (icon == Icons.schedule) {
      return Icon(
        icon,
        color: BaseThemeWidget.of(context).colors.contentSecondary,
        size: size,
      );
    }
    return NutritionIconWidget(icon, size: size);
  }
}

final class OptionWidget extends StatelessWidget {
  const OptionWidget({
    super.key,
    this.multiple = false,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.detail,
  });
  final String title;
  final IconData icon;
  final String? detail;
  final bool selected, multiple;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => BaseChoiceTileWidget(
    title: JourneyTextWidget(title, 16, 23),
    detail: detail == null
        ? null
        : JourneyTextWidget(detail!, 14, 20, muted: true),
    leading: ProfileIconWidget(icon, size: 36),
    selected: selected,
    multiple: multiple,
    onTap: onTap,
  );
}

final class ProfileLineWidget extends StatelessWidget {
  const ProfileLineWidget({
    super.key,
    required this.title,
    required this.detail,
    required this.onTap,
    required this.icon,
    this.active,
  });
  final String title, detail;
  final VoidCallback onTap;
  final bool? active;
  final IconData icon;
  @override
  Widget build(BuildContext context) => BaseReviewRowWidget(
    title: JourneyTextWidget(title, 16, 22),
    detail: JourneyTextWidget(detail, 14, 20, muted: true),
    leading: ProfileIconWidget(icon),
    action: active == null
        ? BaseReviewEdit(onTap)
        : BaseReviewToggle(active!, (_) => onTap()),
  );
}

final class ProfileNoteWidget extends StatelessWidget {
  const ProfileNoteWidget({
    super.key,
    required this.text,
    this.tracking,
    required this.icon,
  });
  final String text;
  final double? tracking;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: BaseThemeWidget.of(context).colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        ProfileIconWidget(icon, size: 28),
        const SizedBox(width: 14),
        Expanded(
          child: JourneyTextWidget(
            text,
            14,
            20,
            muted: true,
            tracking: tracking,
          ),
        ),
      ],
    ),
  );
}

TextStyle wheelStyle(BuildContext context) => TextStyle(
  fontFamily: BaseThemeWidget.of(
    context,
  ).typography.familyFor(BaseTextRole.labelMedium),
  fontFamilyFallback: const ['Inter'],
  fontSize: 24,
  height: 32 / 24,
  letterSpacing: 0,
  fontWeight: FontWeight.w500,
  color: BaseThemeWidget.of(context).colors.contentPrimary,
);
