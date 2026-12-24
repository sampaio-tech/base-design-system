import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import 'hevy_stage.dart';
import 'hevy_copy.dart';
import 'member_copy.dart';
import 'member_activity.dart';
import 'member_parts_widget.dart';
import '../gym/training_sets_widget.dart';
import '../gym/workout_log.dart';
import 'dart:async';

final class FeedWidget extends StatelessWidget {
  const FeedWidget({
    super.key,
    required this.photos,
    required this.go,
    required this.liked,
    required this.like,
    required this.count,
    required this.person,
    required this.unit,
  });
  final HevyPhotos? photos;
  final ValueChanged<HevyMember> go;
  final bool liked;
  final VoidCallback like, person;
  final int count;
  final String unit;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context), titles = HevyCopy.of(context).entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrainingSegmentsWidget(
          labels: [copy.following, titles[const HevyDiscover().position]],
          index: 0,
          onSelect: (value) {
            if (value == 1) go(const HevyDiscover());
          },
        ),
        const SizedBox(height: 8),
        MemberPersonWidget(
          name: 'Ana Martins',
          detail: copy.ago,
          onTap: person,
        ),
        const SizedBox(height: 14),
        JourneyTextWidget(copy.backDay, 22, 30, bold: true),
        const SizedBox(height: 10),
        WorkoutPictureWidget(
          image: photos?.welcome,
          height: 164,
          onTap: () => go(const HevyComments()),
        ),
        const SizedBox(height: 18),
        MemberStatisticsWidget(
          values: const ['35 min', '6', '2'],
          labels: [copy.duration, copy.sets, copy.exercises],
        ),
        const SizedBox(height: 20),
        for (final move in const [Movement.pull, Movement(1, 30, 10)]) ...[
          WorkoutRowWidget(
            image: move.image(photos),
            title: copy.moves[move.index],
            detail: move.detail(copy, unit),
            onTap: () => go(const HevyComments()),
          ),
          if (move == Movement.pull) const Divider(height: 1),
        ],
        Row(
          children: [
            IconButton(
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(32, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: AlignmentDirectional.centerStart,
              ),
              tooltip: copy.like,
              isSelected: liked,
              onPressed: like,
              icon: HevyLikeWidget(liked: liked),
            ),
            Expanded(
              child: JourneyTextWidget(
                '${liked ? 13 : 12} ${copy.likes}',
                14,
                20,
              ),
            ),
            Flexible(
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => go(const HevyComments()),
                child: Text(
                  '${3 + count} ${copy.comments}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    decoration: TextDecoration.underline,
                    color: BaseThemeWidget.of(context).colors.contentPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class DiscoveryWidget extends StatelessWidget {
  const DiscoveryWidget({
    super.key,
    required this.photos,
    required this.search,
    required this.focus,
    required this.following,
    required this.person,
    required this.joined,
    required this.group,
    required this.style,
  });
  final HevyPhotos? photos;
  final TextEditingController search;
  final FocusNode focus;
  final Set<String> following;
  final ValueChanged<String> person;
  final bool joined;
  final VoidCallback group;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberFieldWidget(
          label: copy.people,
          searchStyle: true,
          icon: Icons.search,
          controller: search,
          focus: focus,
          onChanged: (_) {},
        ),
        const SizedBox(height: 18),
        JourneyTextWidget(copy.suggestions, 22, 30, bold: true, tracking: -.61),
        const SizedBox(height: 6),
        ListenableBuilder(
          listenable: search,
          builder: (context, child) => Column(
            children: [
              for (final (index, name) in const [
                'Ana Martins',
                'Bruno Reis',
              ].indexed)
                if (name.toLowerCase().contains(
                  search.text.trim().toLowerCase(),
                ))
                  MemberPersonWidget(
                    name: name,
                    detail: copy.bios[index],
                    selected: following.contains(name),
                    onTap: () => person(name),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        WorkoutPictureWidget(
          image: photos?.running,
          height: 170,
          title: copy.group,
          detail: '${joined ? 19 : 18} ${copy.participants}',
          onTap: group,
        ),
        const SizedBox(height: 12),
        MemberActionWidget(copy.view, onPressed: group, style: style),
      ],
    );
  }
}

final class CommentsWidget extends StatelessWidget {
  const CommentsWidget({
    super.key,
    required this.comments,
    required this.input,
    required this.focus,
    required this.person,
    required this.profile,
    required this.onChange,
    required this.onSubmit,
  });
  final List<String> comments;
  final TextEditingController input;
  final FocusNode focus;
  final VoidCallback person, profile, onSubmit;
  final ValueChanged<String> onChange;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(copy.backDay, 22, 30, bold: true),
        const SizedBox(height: 6),
        MemberPersonWidget(
          name: 'Ana Martins',
          detail: copy.today,
          onTap: person,
        ),
        const SizedBox(height: 9),
        MemberNoteWidget(copy.post),
        const SizedBox(height: 10),
        for (final (name, time, message) in [
          (
            'Lucas Costa',
            copy.portuguese ? 'Há 10 minutos' : '10 minutes ago',
            copy.question,
          ),
          (
            'Ana Martins',
            copy.portuguese ? 'Há 5 minutos' : '5 minutes ago',
            copy.answer,
          ),
          for (final text in comments) ('Lucas Costa', copy.now, text),
        ]) ...[
          MemberPersonWidget(
            name: name,
            detail: time,
            onTap: name == 'Ana Martins' ? person : profile,
          ),
          const SizedBox(height: 4),
          JourneyTextWidget(message, 16, 24, muted: true),
          const SizedBox(height: 7),
        ],
        MemberFieldWidget(
          label: copy.comment,
          icon: Icons.edit_outlined,
          controller: input,
          focus: focus,
          onChanged: onChange,
          onSubmit: onSubmit,
        ),
      ],
    );
  }
}

final class RoutineListWidget extends StatelessWidget {
  const RoutineListWidget({
    super.key,
    required this.routines,
    required this.onSelect,
    required this.start,
    required this.create,
    required this.explore,
    required this.style,
    required this.photos,
    required this.active,
  });
  final List<Routine> routines;
  final ValueChanged<Routine> onSelect;
  final VoidCallback start, create, explore;
  final TextStyle style;
  final HevyPhotos? photos;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberActionWidget(
          active ? copy.resume : copy.empty,
          onPressed: start,
          style: style,
        ),
        const SizedBox(height: 18),
        JourneyTextWidget(copy.mine, 22, 30, bold: true),
        const SizedBox(height: 11),
        for (final (index, routine) in routines.indexed) ...[
          if (index > 0) const Divider(height: 1),
          GymLineWidget(
            titleFlex: MediaQuery.sizeOf(context).width >= 370 ? 3 : 1,
            icon: index == 1 ? Icons.bolt : Icons.fitness_center,
            title: routine.name,
            detail: index < 2 ? copy.summaries[index] : null,
            trailing: Flexible(
              flex: MediaQuery.sizeOf(context).width >= 370 ? 2 : 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: JourneyTextWidget(
                      '${routine.moves.length} ${copy.exercises.toLowerCase()}',
                      16,
                      21,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
            onTap: () => onSelect(routine),
          ),
        ],
        const SizedBox(height: 20),
        JourneyTextWidget(copy.explore, 22, 30, bold: true),
        const SizedBox(height: 10),
        WorkoutPictureWidget(
          image: photos?.bench,
          height: 170,
          title: copy.beginner,
          detail: '3 ${copy.week}',
          onTap: explore,
        ),
        const SizedBox(height: 12),
        GymLineWidget(
          icon: Icons.description,
          title: copy.create,
          trailing: const Icon(Icons.chevron_right, size: 18),
          onTap: create,
        ),
      ],
    );
  }
}

final class ExploreWidget extends StatelessWidget {
  const ExploreWidget({
    super.key,
    required this.photos,
    required this.onSelect,
    required this.filter,
    required this.onChange,
    required this.search,
  });
  final HevyPhotos? photos;
  final ValueChanged<Routine> onSelect;
  final int filter;
  final ValueChanged<int> onChange;
  final TextEditingController? search;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (search case final controller?)
          MemberFieldWidget(
            label: copy.search,
            icon: Icons.search,
            controller: controller,
            onChanged: (_) => onChange(filter),
          ),
        TrainingSegmentsWidget(
          labels: copy.filters,
          index: filter,
          onSelect: onChange,
        ),
        const SizedBox(height: 14),
        for (final (index, title) in copy.programs.indexed)
          if ((filter != 1 || index == 1) &&
              title.toLowerCase().contains(
                search?.text.trim().toLowerCase() ?? '',
              )) ...[
            WorkoutPictureWidget(
              image: [photos?.strength, photos?.home, photos?.curl][index],
              height: 156,
              title: title,
              detail: index == 2
                  ? '4 ${copy.exercises.toLowerCase()}'
                  : '${3 - index} ${copy.week}',
              onTap: () => onSelect(
                Routine(
                  title,
                  index == 1
                      ? Movement.home
                      : [...Movement.upper, if (index == 2) Movement.pull],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

final class RoutineDetailsWidget extends StatelessWidget {
  const RoutineDetailsWidget({
    super.key,
    required this.photos,
    required this.routine,
    required this.user,
    required this.unit,
    required this.seconds,
    required this.profile,
    required this.rest,
    required this.select,
  });
  final HevyPhotos? photos;
  final Routine routine;
  final String user, unit;
  final int seconds;
  final VoidCallback profile, rest;
  final ValueChanged<Movement> select;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberPersonWidget(
          name: 'Lucas Costa',
          detail: '$user · 15 ${copy.workouts}',
          onTap: profile,
        ),
        const SizedBox(height: 5),
        for (final move in routine.moves) ...[
          WorkoutRowWidget(
            image: move.image(photos),
            title: copy.moves[move.index],
            detail: move.detail(copy, unit),
            onTap: () => select(move),
          ),
          const Divider(height: 1),
        ],
        GymLineWidget(
          icon: Icons.schedule,
          title: HevyCopy.of(context).entries[const HevyRest().position],
          trailing: Row(
            children: [
              JourneyTextWidget('$seconds s', 16, 22),
              const Icon(Icons.chevron_right, size: 18),
            ],
          ),
          onTap: rest,
        ),
        const SizedBox(height: 23),
        MemberNoteWidget(
          '${routine.moves.length} ${copy.exercises.toLowerCase()} · ${routine.moves.length * 3} ${copy.workSets}',
          icon: Icons.fitness_center,
        ),
      ],
    );
  }
}

final class WorkoutLedgerWidget extends StatelessWidget {
  final List<String>? exerciseNames;
  const WorkoutLedgerWidget({
    this.exerciseNames,
    super.key,
    required this.workout,
    required this.unit,
    required this.elapsed,
    required this.onChange,
  });
  final MemberWorkout workout;
  final String unit;
  final Duration Function() elapsed;
  final void Function(int, List<WorkSet>) onChange;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(workout.name, 14, 20, muted: true),
        ElapsedWidget(elapsed: elapsed),
        JourneyTextWidget(
          '${workout.completed.length} ${copy.sets.toLowerCase()} · ${grouped(workout.volume, copy)} $unit',
          14,
          20,
          muted: true,
        ),
        for (final (index, entry) in workout.entries.indexed) ...[
          SizedBox(height: index == 0 ? 20 : 14),
          JourneyTextWidget(
            (exerciseNames ?? copy.moves)[entry.move.index],
            22,
            30,
            bold: true,
          ),
          const SizedBox(height: 16),
          WorkoutSetsTableWidget(
            separated: true,
            sets: entry.sets,
            previous:
                '${entry.move.load(unit, entry.move.weight > 5 ? -5 : 0)} × ${entry.move.repetitions}',
            unit: unit,
            onChange: (value) => onChange(index, value),
          ),
        ],
      ],
    );
  }
}

final class ElapsedWidget extends StatefulWidget {
  const ElapsedWidget({super.key, required this.elapsed});
  final Duration Function() elapsed;
  @override
  State<ElapsedWidget> createState() => _ElapsedWidgetState();
}

final class _ElapsedWidgetState extends State<ElapsedWidget> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = widget.elapsed();
    return JourneyTextWidget(
      '${time.inMinutes.toString().padLeft(2, "0")}:${(time.inSeconds % 60).toString().padLeft(2, "0")}',
      44,
      52,
      bold: true,
      tracking: -2,
    );
  }
}

final class HevyLikeWidget extends StatelessWidget {
  const HevyLikeWidget({super.key, required this.liked});
  final bool liked;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration,
    child: Icon(
      liked ? Icons.favorite : Icons.favorite_border,
      key: ValueKey(liked),
    ),
  );
}
