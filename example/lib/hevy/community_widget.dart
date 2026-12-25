import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import 'hevy_stage.dart';
import 'hevy_copy.dart';
import 'member_copy.dart';
import 'community_controls_widget.dart';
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
    final copy = MemberCopy.of(context);
    final palette = CommunityPalette.of(context);
    final discover = HevyCopy.of(
      context,
    ).entries[const HevyDiscover().position];
    void openComments() => go(const HevyComments());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (index, label) in [copy.following, discover].indexed)
              Expanded(
                child: Semantics(
                  selected: index == 0,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: index == 0
                          ? palette.accent
                          : palette.muted,
                      minimumSize: const Size(0, 48),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => go(
                      index == 0 ? const HevyFeed() : const HevyDiscover(),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Divider(height: 4, color: palette.rule),
            FractionallySizedBox(
              widthFactor: .5,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        CommunityPersonWidget(
          member: const CommunityAuthor(),
          detail: copy.ago,
          onPressed: person,
        ),
        const SizedBox(height: 10),
        Text(
          copy.backDay,
          style: const TextStyle(
            fontFamily: 'RecipeAction',
            fontWeight: FontWeight.w800,
            fontSize: 25,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          button: true,
          label: '${copy.backDay}, $count ${copy.comments}',
          excludeSemantics: true,
          onTap: openComments,
          child: WorkoutPictureWidget(
            key: const ValueKey('hevy-post-photo'),
            image: photos?.welcome,
            height: 163,
            onTap: openComments,
          ),
        ),
        const SizedBox(height: 18),
        MemberStatisticsWidget(
          values: const ['35 min', '6', '2'],
          labels: [copy.duration, copy.sets, copy.exercises],
        ),
        const SizedBox(height: 10),
        for (final move in const [Movement.pull, Movement(1, 30, 10)])
          InkWell(
            onTap: openComments,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: WorkoutPictureWidget(
                      image: move.image(photos),
                      height: 52,
                      thumbnail: true,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          copy.moves[move.index],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          move.detail(copy, unit),
                          style: TextStyle(fontSize: 14, color: palette.muted),
                        ),
                      ],
                    ),
                  ),
                  const BaseIconWidget(BaseIconData.chevronRight),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Divider(height: 1, color: palette.rule),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              selected: liked,
              child: Tooltip(
                message: copy.like,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: BaseThemeWidget.of(
                      context,
                    ).colors.contentPrimary,
                    minimumSize: const Size(0, 48),
                    padding: EdgeInsets.zero,
                  ),
                  icon: HevyLikeWidget(liked: liked),
                  label: Text(
                    '${liked ? 13 : 12} ${copy.likes}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: like,
                ),
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: palette.accent,
                minimumSize: const Size(0, 48),
                padding: EdgeInsets.zero,
              ),
              onPressed: openComments,
              icon: BaseIconWidget(
                BaseIconData.chat,
                color: palette.accent,
                size: 23,
              ),
              label: Text(
                '$count ${copy.comments}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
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
  });
  final HevyPhotos? photos;
  final TextEditingController search;
  final FocusNode focus;
  final Set<String> following;
  final ValueChanged<String> person;
  final bool joined;
  final VoidCallback group;

  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    final palette = CommunityPalette.of(context);
    const people = [CommunityAuthor(), CommunityRunner()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: search,
          focusNode: focus,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.surface,
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(16),
            ),
            hintText: copy.people,
            hintStyle: TextStyle(color: palette.muted),
            prefixIcon: IconButton(
              tooltip: copy.search,
              onPressed: () {
                search.clear();
                focus.requestFocus();
              },
              icon: BaseIconWidget(
                BaseIconData.search,
                size: 28,
                color: palette.muted,
              ),
            ),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: search,
              builder: (context, value, child) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      onPressed: () {
                        search.clear();
                        focus.requestFocus();
                      },
                      icon: const BaseIconWidget(BaseIconData.deleteAlt),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Text(
          copy.suggestions,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: search,
          builder: (context, child) {
            final matches = people.indexed
                .where(
                  (item) => item.$2.name.toLowerCase().contains(
                    search.text.trim().toLowerCase(),
                  ),
                )
                .toList(growable: false);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (matches.isEmpty) Text(copy.noMatches),
                for (final (index, member) in matches) ...[
                  if (index != matches.first.$1)
                    Divider(height: 16, indent: 58, color: palette.rule),
                  CommunityPersonWidget(
                    member: member,
                    detail: copy.bios[index],
                    following: following.contains(member.name),
                    onPressed: () => person(member.name),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 30),
        Text(
          copy.featured,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        Semantics(
          button: true,
          child: InkWell(
            onTap: group,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: ColoredBox(
                color: const Color(0xff10121c),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WorkoutPictureWidget(image: photos?.running, height: 148),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            copy.group,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '${joined ? 19 : 18} ${copy.participants}',
                            style: const TextStyle(
                              color: Color(0xffe7e6f3),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 17),
        CommunityActionWidget(
          label: copy.view,
          symbol: const MemberGroup(),
          onPressed: group,
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

final class CommentsWidget extends StatelessWidget {
  const CommentsWidget({
    super.key,
    required this.comments,
    required this.image,
    required this.person,
    required this.profile,
  });
  final List<CommunityComment> comments;
  final ImageProvider<Object>? image;
  final VoidCallback person, profile;

  @override
  Widget build(BuildContext context) {
    final palette = CommunityPalette.of(context);
    final copy = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            WorkoutPictureWidget(image: image, height: 62, thumbnail: true),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    copy.backDay,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    copy.workoutSummary,
                    style: TextStyle(fontSize: 14, color: palette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        Divider(height: 40, color: palette.rule),
        for (final item in comments)
          Container(
            margin: EdgeInsetsDirectional.only(
              start: item.reply ? 22 : 0,
              bottom: 24,
            ),
            padding: EdgeInsetsDirectional.only(start: item.reply ? 16 : 0),
            decoration: item.reply
                ? BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: palette.rule, width: 2),
                    ),
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CommunityPersonWidget(
                  member: item.author,
                  detail: item.time,
                  onPressed: item.author is CommunityAuthor ? person : profile,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 58),
                  child: Text(
                    item.text,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final class CommentComposerWidget extends StatelessWidget {
  const CommentComposerWidget({
    super.key,
    required this.input,
    required this.compact,
    required this.focus,
    required this.onSubmit,
  });
  final TextEditingController input;
  final bool compact;
  final FocusNode focus;
  final VoidCallback onSubmit;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    final palette = CommunityPalette.of(context);
    final field = TextField(
      key: const ValueKey('hevy-draft'),
      controller: input,
      focusNode: focus,
      textInputAction: TextInputAction.send,
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: (_) => onSubmit(),
      decoration: InputDecoration(
        filled: true,
        fillColor: palette.surface,
        hintText: copy.comment,
        prefixIcon: const Center(
          widthFactor: 1,
          heightFactor: 1,
          child: CommunityAvatarWidget(CommunityViewer(), radius: 17),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
    final send = ValueListenableBuilder<TextEditingValue>(
      valueListenable: input,
      builder: (context, value, child) => CommunityActionWidget(
        label: copy.send,
        compact: compact,
        symbol: const SendComment(),
        onPressed: value.text.trim().isEmpty ? null : onSubmit,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: palette.rule, height: 1),
        if (!compact) ...[
          const SizedBox(height: 12),
          Text(
            copy.yourComment,
            style: TextStyle(fontWeight: FontWeight.bold, color: palette.muted),
          ),
        ],
        const SizedBox(height: 10),
        Flex(
          direction: compact ? Axis.horizontal : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: compact
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.stretch,
          children: [
            Flexible(
              flex: compact ? 1 : 0,
              fit: compact ? FlexFit.tight : FlexFit.loose,
              child: field,
            ),
            const SizedBox(height: 14, width: 10),
            send,
          ],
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
    required this.volume,
    required this.unit,
    required this.elapsed,
    required this.onChange,
  });
  final MemberWorkout workout;
  final int volume;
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
          '${workout.completed.length} ${copy.sets.toLowerCase()} · ${grouped(volume, copy)} $unit',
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
    duration: communityMotion(context),
    child: liked
        ? CustomPaint(
            key: const ValueKey(true),
            size: const Size.square(26),
            painter: CommunitySymbolPainter(
              const LikedWorkout(),
              CommunityPalette.of(context).liked,
            ),
          )
        : const BaseIconWidget(BaseIconData.heart, key: ValueKey(false)),
  );
}
