import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_copy.dart';
import '../hevy/member_parts_widget.dart';
import 'strong_copy.dart';
import 'strong_stage.dart';
import '../hevy/hevy_copy.dart';
import '../hevy/hevy_flow_widget.dart';
import '../hevy/hevy_stage.dart';
import '../gym/training_banner_widget.dart';

final class StrongAccessWidget extends StatelessWidget {
  const StrongAccessWidget({
    super.key,
    required this.stage,
    required this.photos,
    required this.session,
    required this.onChange,
    required this.connect,
  });
  final StrongStage stage;
  final StrongPhotos? photos;
  final TrainingIntroduction session;
  final ValueChanged<TrainingIntroduction> onChange;
  final ValueChanged<String> connect;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context), access = HevyCopy.of(context);
    final welcome = stage is StrongWelcome, account = stage is StrongAccount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (welcome) ...[
          WorkoutPictureWidget(image: photos?.deadlift, height: 337),
          const SizedBox(height: 20),
        ] else if (!account) ...[
          TrainingBannerWidget(
            center: Icons.favorite,
            first: Icons.monitor_heart,
            last: Icons.check_circle,
            firstTitle: access.permissions.first,
            lastTitle: access.sync,
          ),
          const SizedBox(height: 15),
        ],
        JourneyTextWidget(
          welcome
              ? copy.headline
              : account
              ? copy.account
              : access.health,
          welcome ? 40 : 33,
          welcome ? 44 : 36,
          bold: true,
          tracking: welcome ? -2 : -1.5,
        ),
        const SizedBox(height: 13),
        JourneyTextWidget(
          welcome
              ? copy.intro
              : account
              ? copy.description
              : access.share,
          16,
          23,
          muted: true,
          tracking: -.3,
        ),
        if (account) ...[
          const SizedBox(height: 24),
          AccountChoicesWidget(
            google: photos?.google,
            facebook: photos?.facebook,
            connect: connect,
          ),
        ] else if (!welcome) ...[
          const SizedBox(height: 1),
          for (final (i, enabled) in [
            session.workouts,
            session.pulse,
            session.weight,
          ].indexed) ...[
            if (i > 0) const Divider(height: 1),
            HevyPermissionWidget(
              icon: const [
                Icons.fitness_center,
                Icons.favorite,
                Icons.bar_chart,
              ][i],
              title: access.permissions[i],
              detail: access.details[i],
              enabled: enabled,
              onChange: (value) => onChange(switch (i) {
                0 => session.change(workouts: value),
                1 => session.change(pulse: value),
                _ => session.change(weight: value),
              }),
            ),
          ],
        ],
      ],
    );
  }
}

final class StrongTrainingWidget extends StatelessWidget {
  const StrongTrainingWidget({
    super.key,
    required this.catalog,
    required this.select,
    required this.create,
    required this.start,
    required this.active,
    required this.style,
  });
  final ExerciseCatalog catalog;
  final ValueChanged<Routine> select;
  final VoidCallback create, start;
  final bool active;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context), member = MemberCopy.of(context);
    final routines = [
      Routine(copy.routines.first, Movement.upper),
      Routine(copy.routines[1], ExerciseCatalog.all.skip(1)),
      Routine(copy.routines[2], ExerciseCatalog.all),
      Routine(copy.routines[3], ExerciseCatalog.all.take(4)),
      Routine(copy.routines[4], ExerciseCatalog.all),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberActionWidget(
          active ? member.resume : member.empty,
          onPressed: start,
          style: style,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: JourneyTextWidget(member.mine, 22, 30, bold: true)),
            IconButton(
              tooltip: member.create,
              onPressed: create,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        for (final i in [0, 1, 2, 3, 4])
          if (i == 2) ...[
            const SizedBox(height: 19),
            JourneyTextWidget(copy.examples, 22, 30, bold: true),
            const SizedBox(height: 10),
            WorkoutPictureWidget(
              image: catalog.photos?.bench,
              height: 154,
              title: routines[i].name,
              detail: '6 ${member.exercises.toLowerCase()} · 50 min',
              onTap: () => select(routines[i]),
            ),
            const SizedBox(height: 12),
          ] else ...[
            if (i == 1 || i == 4) const Divider(height: 1),
            GymLineWidget(
              titleFlex: 3,
              icon: const [
                Icons.fitness_center,
                Icons.bolt,
                Icons.add,
                Icons.star,
                Icons.monitor_heart,
              ][i],
              title: routines[i].name,
              detail: i < 2 ? copy.last[i] : null,
              trailing: Flexible(
                flex: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: JourneyTextWidget(
                        '${routines[i].moves.length} ${member.exercises.toLowerCase()}',
                        16,
                        21,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
              onTap: () => select(routines[i]),
            ),
          ],
      ],
    );
  }
}

final class StrongExerciseListWidget extends StatefulWidget {
  const StrongExerciseListWidget({
    super.key,
    required this.stage,
    required this.catalog,
    required this.selection,
    required this.onSelect,
  });
  final StrongStage stage;
  final ExerciseCatalog catalog;
  final List<Movement> selection;
  final ValueChanged<Movement> onSelect;
  @override
  State<StrongExerciseListWidget> createState() =>
      _StrongExerciseListWidgetState();
}

final class _StrongExerciseListWidgetState
    extends State<StrongExerciseListWidget> {
  final query = TextEditingController();
  int filter = 0;
  String? criterion;
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  Future<void> choose(int value) async {
    if (value == 0) {
      setState(() {
        filter = 0;
        criterion = null;
      });
      return;
    }
    final copy = StrongCopy.of(context);
    final options = (value == 1 ? copy.muscles : copy.equipment).toSet();
    final choice = await BaseAdaptiveSheetWidget.show<String>(
      context,
      preferredHeight: 92 + 56.0 * options.length,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: JourneyTextWidget(copy.filters[value], 22, 30, bold: true),
          ),
          for (final label in options)
            ListTile(
              selected: filter == value && criterion == label,
              title: Text(label),
              trailing: BaseSelectionMotionWidget(
                selected: filter == value && criterion == label,
                child: const Icon(Icons.check),
              ),
              onTap: () =>
                  Navigator.of(context, rootNavigator: true).pop(label),
            ),
        ],
      ),
    );
    if (choice != null && mounted) {
      setState(() {
        filter = value;
        criterion = choice;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context),
        tutorial = widget.stage is StrongTutorial,
        picker = widget.stage is StrongPicker;
    final source = tutorial
        ? const [Movement.bench, ExerciseCatalog.deadlift, Movement.row]
        : picker
        ? ExerciseCatalog.all
        : ExerciseCatalog.library;
    final moves = source
        .where(
          (move) =>
              copy.names[move.index].toLowerCase().contains(
                query.text.trim().toLowerCase(),
              ) &&
              (filter == 0 ||
                  (filter == 1
                          ? copy.muscles[move.index]
                          : copy.equipment[widget.catalog.equipment(move)]) ==
                      criterion),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberFieldWidget(
          label: copy.search,
          searchStyle: true,
          icon: Icons.search,
          controller: query,
          onChanged: (_) => setState(() {}),
        ),
        if (!tutorial) ...[
          const SizedBox(height: 12),
          TrainingSegmentsWidget(
            labels: copy.filters,
            index: filter,
            onSelect: choose,
          ),
        ],
        const SizedBox(height: 14),
        for (final (i, move) in moves.indexed) ...[
          if (i > 0) const Divider(height: 1),
          MergeSemantics(
            child: Semantics(
              button: true,
              selected: picker ? widget.selection.contains(move) : null,
              child: WorkoutRowWidget(
                selected: picker && widget.selection.contains(move),
                image: widget.catalog.image(move),
                title: copy.names[move.index],
                detail:
                    copy.muscles[move.index] +
                    (picker && move.index < 3
                        ? ' · ${copy.equipment.first}'
                        : ''),
                onTap: () => widget.onSelect(move),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

final class StrongTutorialWidget extends StatefulWidget {
  const StrongTutorialWidget({
    super.key,
    required this.style,
    required this.onNext,
    required this.dismiss,
  });
  final TextStyle style;
  final VoidCallback onNext, dismiss;
  @override
  State<StrongTutorialWidget> createState() => _StrongTutorialWidgetState();
}

final class _StrongTutorialWidgetState extends State<StrongTutorialWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController presentation =
      BottomSheet.createAnimationController(this);
  late final slide = Tween<Offset>(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).animate(presentation);
  @override
  void initState() {
    super.initState();
    presentation.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) presentation.value = 1;
  }

  @override
  void dispose() {
    presentation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: ModalBarrier(
            dismissible: true,
            onDismiss: widget.dismiss,
            color: Colors.black.withValues(alpha: .47),
            semanticsLabel: MaterialLocalizations.of(
              context,
            ).modalBarrierDismissLabel,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: slide,
            child: BottomSheet(
              animationController: presentation,
              onClosing: widget.dismiss,
              showDragHandle: false,
              elevation: 0,
              backgroundColor: BaseThemeWidget.of(
                context,
              ).colors.backgroundPrimary,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (context) => Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 30),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            MediaQuery.paddingOf(
                              context,
                            ).bottom.clamp(38, double.infinity),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              JourneyTextWidget(
                                copy.tutorial,
                                22,
                                30,
                                bold: true,
                              ),
                              const SizedBox(height: 12),
                              JourneyTextWidget(
                                copy.guide,
                                16,
                                23,
                                muted: true,
                                tracking: -.2,
                              ),
                              const SizedBox(height: 28),
                              MemberActionWidget(
                                copy.choose,
                                onPressed: widget.onNext,
                                style: widget.style,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 48,
                    child: Semantics(
                      button: true,
                      label: MaterialLocalizations.of(
                        context,
                      ).modalBarrierDismissLabel,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.dismiss,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 34),
                          child: Center(
                            child: Container(
                              key: const ValueKey('strong/tutorial/handle'),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: BaseThemeWidget.of(
                                  context,
                                ).colors.borderOpaque,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

final class StrongRoutineWidget extends StatelessWidget {
  const StrongRoutineWidget({
    super.key,
    required this.routine,
    required this.catalog,
    required this.seconds,
    required this.configure,
    required this.onSelect,
  });
  final Routine routine;
  final ExerciseCatalog catalog;
  final int seconds;
  final VoidCallback configure;
  final ValueChanged<Movement> onSelect;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context), member = MemberCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkoutPictureWidget(
          image: catalog.image(routine.moves.first),
          height: 173,
          title: routine.name,
          detail:
              '${routine.moves.length} ${member.exercises.toLowerCase()} · ${routine.moves.length * 3} ${member.sets.toLowerCase()}',
        ),
        const SizedBox(height: 12),
        for (final move in routine.moves) ...[
          WorkoutRowWidget(
            image: catalog.image(move),
            title: copy.names[move.index],
            detail: move.detail(member, 'kg'),
            onTap: () => onSelect(move),
          ),
          const Divider(height: 1),
        ],
        GymLineWidget(
          icon: Icons.schedule,
          title: copy.interval,
          onTap: configure,
          trailing: Row(
            children: [
              JourneyTextWidget(timerLabel(seconds), 16, 20),
              const Icon(Icons.chevron_right, size: 18),
            ],
          ),
        ),
      ],
    );
  }
}

String timerLabel(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, "0")}:${(seconds % 60).toString().padLeft(2, "0")}';

final class AccountChoicesWidget extends StatelessWidget {
  const AccountChoicesWidget({
    super.key,
    this.google,
    this.facebook,
    required this.connect,
  });
  final ImageProvider<Object>? google, facebook;
  final ValueChanged<String> connect;
  @override
  Widget build(BuildContext context) {
    final copy = StrongCopy.of(context),
        access = HevyCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, label) in [
          access.providers.first,
          access.providers[1],
          copy.facebook,
          access.providers.last,
        ].indexed) ...[
          if (index > 0) const SizedBox(height: 11),
          BasePressButtonWidget(
            style: FilledButton.styleFrom(
              backgroundColor: switch (index) {
                0 => colors.contentPrimary,
                1 =>
                  Theme.of(context).brightness == Brightness.dark
                      ? colors.backgroundSecondary
                      : colors.backgroundPrimary,
                2 => const Color(0xff0866de),
                _ => colors.backgroundSecondary,
              },
              foregroundColor: index == 0
                  ? colors.contentInverse
                  : index == 2
                  ? Colors.white
                  : colors.contentPrimary,
              minimumSize: const Size(0, 56),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: index == 1
                    ? BorderSide(color: colors.borderOpaque)
                    : BorderSide.none,
              ),
              textStyle: const TextStyle(
                fontFamily: 'UberMoveText-Medium',
                fontFamilyFallback: ['Inter'],
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
            onPressed: () => connect(label),
            child: Row(
              children: [
                if ((index == 1
                        ? google
                        : index == 2
                        ? facebook
                        : null)
                    case final image?)
                  Image(
                    image: image,
                    width: 24,
                    height: 24,
                    excludeFromSemantics: true,
                    errorBuilder: (_, error, trace) =>
                        const Icon(Icons.account_circle_outlined),
                  )
                else
                  Icon(
                    const [
                      Icons.apple,
                      Icons.account_circle_outlined,
                      Icons.person_outline,
                      Icons.mail_outline,
                    ][index],
                  ),
                Expanded(child: Text(label, textAlign: TextAlign.center)),
                const SizedBox(width: 24),
              ],
            ),
          ),
        ],
        const SizedBox(height: 11),
        TextButton(
          onPressed: () => connect(access.signIn),
          child: Text.rich(
            TextSpan(
              text: '${access.existing} ',
              children: [
                TextSpan(
                  text: access.signIn,
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ],
            ),
            style: TextStyle(
              color: colors.contentPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
