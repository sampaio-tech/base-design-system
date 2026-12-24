import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/training_copy.dart';
import '../gym/training_sets_widget.dart';
import '../gym/workout_log.dart';
import '../hevy/community_widget.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_copy.dart';
import 'strong_copy.dart';
import 'strong_session_widget.dart';

final class StrongLedgerWidget extends StatelessWidget {
  const StrongLedgerWidget({
    super.key,
    required this.workout,
    required this.elapsed,
    required this.onChange,
  });
  final MemberWorkout workout;
  final Duration Function() elapsed;
  final void Function(int, List<WorkSet>) onChange;

  @override
  Widget build(BuildContext context) {
    final palette = SessionPalette.of(context);
    final member = MemberCopy.of(context);
    final names = StrongCopy.of(context).names;
    final count = workout.completed.length;
    final total = workout.entries.expand((entry) => entry.sets).length;
    final next = workout.entries.indexWhere(
      (entry) => entry.sets.any((item) => !item.done),
    );
    final completed = '$count ${member.sets.toLowerCase()}';
    final load = '${grouped(workout.volume, member)} kg';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          workout.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ElapsedWidget(elapsed: elapsed),
            if (count < 2)
              Text('$completed · $load', style: const TextStyle(fontSize: 15))
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    completed,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(load, style: const TextStyle(fontSize: 16)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 5),
        Semantics(
          label: TrainingCopy.of(context).completed,
          value: '$count / $total',
          child: total > 24
              ? LinearProgressIndicator(
                  value: count / total,
                  color: palette.check,
                )
              : Row(
                  children: [
                    for (var index = 0; index < total; index++)
                      Expanded(
                        child: Container(
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: index < count ? palette.check : palette.rule,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        for (final (index, entry) in workout.entries.indexed) ...[
          const SizedBox(height: 15),
          Text(
            names[entry.move.index],
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          StrongSetsWidget(
            entry: entry,
            current: index == next,
            onChange: (sets) => onChange(index, sets),
          ),
        ],
      ],
    );
  }
}

final class StrongSetsWidget extends StatelessWidget {
  const StrongSetsWidget({
    super.key,
    required this.entry,
    required this.current,
    required this.onChange,
  });
  final LoggedMovement entry;
  final bool current;
  final ValueChanged<List<WorkSet>> onChange;

  void replace(int index, WorkSet value) =>
      onChange(List<WorkSet>.unmodifiable([...entry.sets]..[index] = value));

  Future<void> edit(BuildContext context, int index, bool weight) async {
    final item = entry.sets[index];
    final value = await BaseAdaptiveSheetWidget.show<int>(
      context,
      preferredHeight: 296,
      child: SetValueWidget(
        title: weight ? 'kg' : TrainingCopy.of(context).columns.last,
        initial: weight ? item.weight : item.repetitions,
        minimum: weight ? 0 : 1,
      ),
    );
    if (!context.mounted || value == null) return;
    final changed = (
      weight: weight ? value : item.weight,
      repetitions: weight ? item.repetitions : value,
      done: item.done,
    );
    if (changed != item) {
      replace(index, (
        weight: changed.weight,
        repetitions: changed.repetitions,
        done: false,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = SessionPalette.of(context);
    final labels = TrainingCopy.of(context);
    final move = entry.move;
    final previous =
        '${move.load("kg", move.weight > 5 ? -5 : 0)} × ${move.repetitions}';
    final next = current ? entry.sets.indexWhere((item) => !item.done) : -1;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 140);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (index, label) in labels.columns.indexed)
              Expanded(
                flex: index == 1 ? 2 : 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            const SizedBox(
              width: 48,
              child: Center(child: BaseIconWidget(BaseIconData.check)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final (index, item) in entry.sets.indexed)
          AnimatedContainer(
            duration: duration,
            decoration: BoxDecoration(
              color: item.done
                  ? palette.completed
                  : index == next
                  ? palette.hint
                  : null,
              border: Border.fromBorderSide(
                BorderSide(
                  color: BaseThemeWidget.of(context).colors.backgroundPrimary,
                  width: 1,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text('${index + 1}', textAlign: TextAlign.center),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    previous,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                for (final weight in [true, false])
                  SizedBox(
                    width: 52,
                    child: Semantics(
                      button: true,
                      label:
                          '${labels.set} ${index + 1}, ${weight ? "kg" : labels.columns.last}',
                      child: InkWell(
                        onTap: () => edit(context, index, weight),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 36),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 6,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: item.done
                                ? null
                                : Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            '${weight ? item.weight : item.repetitions}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                SizedBox.square(
                  dimension: 48,
                  child: Transform.scale(
                    scale: 1.35,
                    child: Checkbox(
                      semanticLabel: '${labels.set} ${index + 1}',
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      side: BorderSide(
                        color: index == next
                            ? palette.action
                            : Theme.of(context).hintColor,
                      ),
                      activeColor: palette.check,
                      checkColor: palette.foreground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      value: item.done,
                      onChanged: (value) => replace(index, (
                        weight: item.weight,
                        repetitions: item.repetitions,
                        done: value == true,
                      )),
                    ),
                  ),
                ),
              ],
            ),
          ),
        TextButton.icon(
          style: TextButton.styleFrom(
            backgroundColor: palette.surface,
            foregroundColor: palette.action,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: BaseIconWidget(BaseIconData.plus, color: palette.action),
          label: Text(
            labels.add,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          onPressed: () => onChange(
            List<WorkSet>.unmodifiable([
              ...entry.sets,
              (
                weight: entry.sets.last.weight,
                repetitions: entry.sets.last.repetitions,
                done: false,
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
