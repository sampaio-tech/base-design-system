import 'workout_log.dart';
import 'dart:async';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import 'gym_media_widget.dart';
import 'gym_stage.dart';
import 'training_copy.dart';
import 'training_media_widget.dart';

final class GymCatalogWidget extends StatefulWidget {
  const GymCatalogWidget({
    super.key,
    required this.photos,
    required this.onSelect,
  });
  final WorkoutPhotos photos;
  final ValueChanged<int> onSelect;
  @override
  State<GymCatalogWidget> createState() => _GymCatalogWidgetState();
}

final class _GymCatalogWidgetState extends State<GymCatalogWidget> {
  String query = '';
  int filter = 0;
  @override
  Widget build(BuildContext context) {
    final copy = TrainingCopy.of(context);
    final order = List.generate(copy.exercises.length, (index) => index);
    final category = filter == 2 ? copy.tools : copy.muscles;
    if (filter != 0) {
      order.sort((a, b) => category[a].compareTo(category[b]));
    }
    order.removeWhere(
      (index) => !'${copy.exercises[index]} ${category[index]}'
          .toLowerCase()
          .contains(query),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: copy.search,
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: BaseThemeWidget.of(context).colors.backgroundSecondary,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) =>
              setState(() => query = value.toLowerCase().trim()),
        ),
        const SizedBox(height: 12),
        TrainingSegmentsWidget(
          labels: copy.catalog,
          index: filter,
          onSelect: (value) => setState(() => filter = value),
        ),
        const SizedBox(height: 15),
        if (order.isEmpty) Text(copy.empty),
        for (final index in order) ...[
          WorkoutRowWidget(
            image: widget.photos.exercise(index),
            title: copy.exercises[index],
            detail: category[index],
            onTap: () => widget.onSelect(index),
          ),
          if (index != order.last) const Divider(height: 1),
        ],
      ],
    );
  }
}

final class GymSetsWidget extends StatelessWidget {
  const GymSetsWidget({
    super.key,
    required this.exercise,
    required this.photo,
    required this.sets,
    required this.onChange,
    required this.rest,
    required this.onRest,
  });
  final int exercise, rest;
  final ImageProvider<Object>? photo;
  final List<WorkSet> sets;
  final ValueChanged<List<WorkSet>> onChange;
  final VoidCallback onRest;
  @override
  Widget build(BuildContext context) {
    final copy = TrainingCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkoutPictureWidget(
          image: photo,
          height: 287,
          title: copy.exercises[exercise],
          detail: '${copy.muscles[exercise]} · ${copy.tools[exercise]}',
        ),
        const SizedBox(height: 20),
        JourneyTextWidget(copy.sets, 22, 28, bold: true, tracking: -.75),
        const SizedBox(height: 17),
        WorkoutSetsTableWidget(
          sets: sets,
          onChange: onChange,
          previous: '15 × 10',
          unit: 'kg',
        ),
        const SizedBox(height: 5),
        GymLineWidget(
          icon: Icons.schedule,
          title: copy.rest,
          trailing: Text('$rest s'),
          onTap: onRest,
        ),
      ],
    );
  }
}

final class WorkoutSetsTableWidget extends StatelessWidget {
  final bool separated;
  const WorkoutSetsTableWidget({
    this.separated = false,
    super.key,
    required this.sets,
    required this.onChange,
    required this.previous,
    required this.unit,
  });
  final List<WorkSet> sets;
  final ValueChanged<List<WorkSet>> onChange;
  final String previous, unit;
  void update(int index, WorkSet next) =>
      onChange(List.unmodifiable([...sets]..[index] = next));
  Future<void> edit(BuildContext context, int index, bool weight) async {
    final item = sets[index];
    final copy = TrainingCopy.of(context);
    final value = await BaseAdaptiveSheetWidget.show<int>(
      context,
      preferredHeight: 296,
      child: SetValueWidget(
        title: weight ? unit : copy.columns.last,
        initial: weight ? item.weight : item.repetitions,
        minimum: weight ? 0 : 1,
      ),
    );
    if (context.mounted && value != null) {
      update(index, (
        weight: weight ? value : item.weight,
        repetitions: weight ? item.repetitions : value,
        done: false,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = TrainingCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final theme = BaseThemeWidget.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, label) in copy.columns.indexed)
              Expanded(
                flex: i == 1 ? 2 : 1,
                child: JourneyTextWidget(
                  i == 2 ? unit : label,
                  13,
                  20,
                  center: true,
                  muted: true,
                ),
              ),
            const SizedBox(width: 48, child: Icon(Icons.check, size: 16)),
          ],
        ),
        const SizedBox(height: 6),
        for (final (index, item) in sets.indexed)
          BaseThemeWidget(
            data: item.done
                ? BaseLightThemeData(typography: theme.typography)
                : theme,
            child: Container(
              margin: separated
                  ? const EdgeInsets.symmetric(vertical: 1.5)
                  : null,
              decoration: BoxDecoration(
                color: item.done ? const Color(0xffc8f5de) : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: JourneyTextWidget(
                      '${index + 1}',
                      16,
                      20,
                      center: true,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: JourneyTextWidget(
                      previous,
                      14,
                      19,
                      center: true,
                      muted: true,
                    ),
                  ),
                  for (final weight in [true, false])
                    Expanded(
                      child: Semantics(
                        label: weight ? unit : copy.columns.last,
                        button: true,
                        child: InkWell(
                          onTap: () => edit(context, index, weight),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: separated ? 3.5 : 5,
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              constraints: const BoxConstraints(minHeight: 34),
                              decoration: BoxDecoration(
                                color: item.done
                                    ? null
                                    : colors.backgroundSecondary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: JourneyTextWidget(
                                '${weight ? item.weight : item.repetitions}',
                                16,
                                20,
                                center: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: 48,
                    height: separated ? 41 : 44,
                    child: Center(
                      child: Transform.scale(
                        scale: 1.45,
                        child: Checkbox(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          fillColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? const Color(0xff008b50)
                                : colors.backgroundSecondary,
                          ),
                          visualDensity: const VisualDensity(vertical: -1),
                          semanticLabel: '${copy.set} ${index + 1}',
                          value: item.done,

                          checkColor: Colors.white,
                          onChanged: (value) => update(index, (
                            weight: item.weight,
                            repetitions: item.repetitions,
                            done: value == true,
                          )),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: colors.backgroundSecondary,
            foregroundColor: colors.contentPrimary,
            minimumSize: Size(0, separated ? 41 : 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => onChange(
            List.unmodifiable([
              ...sets,
              (
                weight: sets.last.weight,
                repetitions: sets.last.repetitions,
                done: false,
              ),
            ]),
          ),
          child: JourneyTextWidget('+  ${copy.add}', 15, 20, center: true),
        ),
      ],
    );
  }
}

final class SetValueWidget extends StatefulWidget {
  const SetValueWidget({
    super.key,
    required this.title,
    required this.initial,
    required this.minimum,
  });
  final String title;
  final int initial, minimum;
  @override
  State<SetValueWidget> createState() => _SetValueWidgetState();
}

final class _SetValueWidgetState extends State<SetValueWidget> {
  late int? value = widget.initial;
  bool get valid => value != null && value! >= widget.minimum && value! <= 999;
  void save() {
    if (valid) Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        header: true,
        child: JourneyTextWidget(widget.title, 22, 30, bold: true),
      ),
      const SizedBox(height: 14),
      TextFormField(
        initialValue: '${widget.initial}',
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => save(),
        onChanged: (text) =>
            setState(() => value = int.tryParse(text, radix: 10)),
      ),
      const SizedBox(height: 16),
      BasePressButtonWidget(
        onPressed: valid ? save : null,
        child: Text(MaterialLocalizations.of(context).saveButtonLabel),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
    ],
  );
}

final class GymTimerWidget extends StatefulWidget {
  final String? title, heading, duration;
  final Widget? footer;
  final ({String restart, Widget running, Widget paused, Widget completed})?
  feedback;
  final String unit;
  const GymTimerWidget({
    this.title,
    this.heading,
    this.alignCountdown = false,
    this.duration,
    this.footer,
    this.feedback,
    this.unit = 'kg',
    super.key,
    required this.seconds,
    required this.initial,
    required this.photo,
    required this.exercise,
    required this.sets,
    required this.onResume,
  });
  final bool alignCountdown;
  final int seconds, initial, exercise;
  final ImageProvider<Object>? photo;
  final List<WorkSet> sets;
  final VoidCallback onResume;
  @override
  State<GymTimerWidget> createState() => _GymTimerWidgetState();
}

final class _GymTimerWidgetState extends State<GymTimerWidget> {
  late int remaining = widget.initial;
  Timer? timer;
  bool get active => timer?.isActive == true;
  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    int last = 0;
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      adjust(last - tick.tick);
      last = tick.tick;
    });
  }

  void toggleTimer() {
    setState(() {
      if (active) {
        timer?.cancel();
      } else {
        if (remaining == 0) remaining = widget.seconds;
        start();
      }
    });
  }

  void adjust(int amount) {
    setState(() {
      remaining = (remaining + amount).clamp(0, 3599);
      if (remaining == 0) timer?.cancel();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = TrainingCopy.of(context);
    final feedback = widget.feedback;
    final footer = feedback == null
        ? widget.footer
        : remaining == 0
        ? feedback.completed
        : active
        ? feedback.running
        : feedback.paused;
    final play = remaining == 0 && feedback != null
        ? feedback.restart
        : copy.play;
    final number = widget.sets
        .indexWhere((item) => !item.done)
        .clamp(0, widget.sets.length - 1);
    final item = widget.sets[number];
    final display =
        "${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.alignCountdown && widget.heading != null
              ? 26
              : widget.alignCountdown
              ? 29
              : 28,
        ),
        Center(
          child: SizedBox.square(
            dimension: 230,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  semanticsLabel: widget.duration ?? copy.remaining,

                  value: (remaining / widget.seconds).clamp(0, 1),
                  strokeWidth: 16,
                  color: const Color(0xff276ef1),
                  backgroundColor: BaseThemeWidget.of(
                    context,
                  ).colors.backgroundTertiary,
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(0, widget.alignCountdown ? 3 : 0),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            JourneyTextWidget(
                              display,
                              widget.alignCountdown ? 60 : 58,
                              68,
                              bold: true,
                              tracking: -2,
                            ),
                            JourneyTextWidget(
                              widget.duration ?? copy.remaining,
                              16,
                              24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: widget.alignCountdown ? 39 : 40),
        if (widget.alignCountdown)
          BaseActionGroupWidget(
            style: const TextStyle(
              fontFamily: 'UberMoveText-Medium',
              fontFamilyFallback: ['Inter'],
              fontWeight: FontWeight.w500,
              fontSize: 14,
              letterSpacing: -.2,
            ),
            actions: [
              (label: '−15 s', onPressed: () => adjust(-15), prominent: false),
              (
                label: active ? copy.pause : play,
                onPressed: toggleTimer,
                prominent: true,
              ),
              (label: '+15 s', onPressed: () => adjust(15), prominent: false),
            ],
          )
        else
          TrainingSegmentsWidget(
            labels: ['−15 s', active ? copy.pause : play, '+15 s'],
            index: 1,
            onSelect: (value) =>
                value == 1 ? toggleTimer() : adjust(value == 0 ? -15 : 15),
          ),
        SizedBox(
          height: widget.alignCountdown && widget.heading != null ? 17 : 14,
        ),
        if (widget.heading case final heading?) ...[
          JourneyTextWidget(
            heading,
            22,
            30,
            bold: true,
            tracking: widget.alignCountdown ? -.78 : null,
          ),
          const SizedBox(height: 10),
        ],
        WorkoutRowWidget(
          image: widget.photo,
          title: widget.title ?? copy.exercises[widget.exercise],
          detail:
              '${copy.set} ${number + 1} ${copy.outOf} ${widget.sets.length} · ${item.weight} ${widget.unit} × ${item.repetitions}',
          onTap: widget.onResume,
        ),
        SizedBox(
          height: widget.alignCountdown && widget.heading == null
              ? 13
              : footer == null
              ? 16
              : 26,
        ),
        footer ?? WorkoutPictureWidget(image: widget.photo, height: 116),
      ],
    );
  }
}
