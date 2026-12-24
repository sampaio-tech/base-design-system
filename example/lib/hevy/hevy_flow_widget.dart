import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/gym_media_widget.dart';
import '../gym/report_chart_widget.dart';
import '../gym/report_copy.dart';
import '../gym/training_banner_widget.dart';
import '../gym/training_media_widget.dart';
import '../gym/training_sets_widget.dart';
import '../journey/fonts.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import 'hevy_copy.dart';
import 'member_widget.dart';
import 'hevy_stage.dart';
import 'hevy_intro_widget.dart';

final class HevyFlowWidget extends StatefulWidget {
  const HevyFlowWidget({
    super.key,
    required this.initial,
    required this.onExit,
    this.photos,
  });
  final HevyStage initial;
  final VoidCallback onExit;
  final HevyPhotos? photos;
  @override
  State<HevyFlowWidget> createState() => _HevyFlowWidgetState();
}

final class _HevyFlowWidgetState extends State<HevyFlowWidget> {
  late HevyStage stage = widget.initial;
  TrainingIntroduction session = const TrainingIntroduction();
  final email = TextEditingController(text: 'lucas@example.com');
  final password = TextEditingController(text: '••••••••••');
  final username = TextEditingController(text: '@lucascosta');
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    username.dispose();
    super.dispose();
  }

  int? get error {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.text.trim())) {
      return 0;
    }
    if (password.text.length < 8) return 1;
    if (!RegExp(r'^@?[a-zA-Z0-9_]{3,20}$').hasMatch(username.text.trim())) {
      return 2;
    }
    return null;
  }

  void go(HevyStage next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => stage = next);
  }

  void change(TrainingIntroduction next) => setState(() => session = next);
  void back() {
    if (stage is HevyWelcome) {
      widget.onExit();
      return;
    }
    go(HevyStage.order[stage.position - 1]);
  }

  Future<bool> explain(String title, String detail) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(detail),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('OK'),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> finish() async {
    final copy = HevyCopy.of(context);
    if (await explain(copy.end, copy.demo) && mounted) {
      go(const HevyFeed());
    }
  }

  void skip() {
    if (stage is HevyHealth) {
      change(session.change(workouts: false, pulse: false, weight: false));
      go(const HevySets());
    } else {
      finish();
    }
  }

  void next() {
    if (stage is HevyRegistration && error != null) return;
    if (stage is HevyProgress) {
      finish();
      return;
    }
    go(HevyStage.order[stage.position + 1]);
  }

  @override
  Widget build(BuildContext context) {
    final copy = HevyCopy.of(context);
    if (stage case final HevyMember member) {
      return MemberWidget(
        initial: member,
        photos: widget.photos,
        unit: session.unit,
        username: username.text,
        onBack: widget.initial is HevyMember ? widget.onExit : back,
        onExit: widget.onExit,
      );
    }
    final theme = BaseThemeWidget.of(context);
    final padding = MediaQuery.paddingOf(context);
    final welcome = stage is HevyWelcome,
        health = stage is HevyHealth,
        sets = stage is HevySets,
        progress = stage is HevyProgress;
    final branded = welcome || sets || progress;
    final best = session.best;
    final checked = session.sets.where((s) => s.done).length;
    final primary = health
        ? copy.connect
        : progress
        ? copy.start
        : copy.next;
    final disabled =
        (stage is HevyRegistration && error != null) ||
        (health && !session.workouts && !session.pulse && !session.weight) ||
        (sets && best == null);
    final actionStyle = primaryActionStyle(
      context,
      TextStyle(
        fontFamily: theme.typography.familyFor(BaseTextRole.labelLarge),
        fontFamilyFallback: const ['Inter'],
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: -.15,
      ),
    );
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
            padding.top.clamp(47, double.infinity),
            20,
            padding.bottom.clamp(health ? 15 : 32, double.infinity),
          ),
          child: CustomScrollView(
            key: ValueKey(stage),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (!branded) BackButton(onPressed: back),
                        Expanded(
                          child: JourneyTextWidget(
                            branded ? 'Hevy' : copy.entries[stage.position],
                            branded ? 26 : 20,
                            32,
                            bold: true,
                            center: !branded,
                            tracking: -.75,
                          ),
                        ),
                        if (health || progress || sets)
                          TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: EdgeInsets.zero,
                              alignment: AlignmentDirectional.centerEnd,
                            ),
                            onPressed: skip,
                            child: JourneyTextWidget(
                              copy.skip,
                              15,
                              20,
                              muted: true,
                            ),
                          )
                        else
                          const SizedBox.square(dimension: 48),
                      ],
                    ),
                    SizedBox(
                      height: welcome
                          ? 15
                          : health
                          ? 17
                          : 16,
                    ),
                    if (welcome)
                      HevyWelcomeWidget(
                        image: widget.photos?.welcome,
                        providerIcon: widget.photos?.providerIcon,
                        onContinue: next,
                        onExplain: (label) => explain(label, copy.demo),
                      )
                    else if (stage is HevyRegistration)
                      HevyRegistrationWidget(
                        email: email,
                        password: password,
                        username: username,
                        error: error,
                        onUpdate: (_) => setState(() {}),
                        onSubmit: next,
                      )
                    else if (stage is HevyUnits)
                      HevyUnitsWidget(state: session, onChange: change)
                    else if (health) ...[
                      TrainingBannerWidget(
                        center: Icons.favorite,
                        first: Icons.monitor_heart,
                        last: Icons.check_circle,
                        firstTitle: copy.permissions.first,
                        lastTitle: copy.sync,
                      ),
                      const SizedBox(height: 15),
                      JourneyTextWidget(
                        copy.health,
                        33,
                        36,
                        bold: true,
                        tracking: -1.5,
                      ),
                      const SizedBox(height: 13),
                      JourneyTextWidget(
                        copy.share,
                        16,
                        23,
                        muted: true,
                        tracking: -.3,
                      ),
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
                          title: copy.permissions[i],
                          detail: copy.details[i],
                          enabled: enabled,
                          onChange: (value) => change(switch (i) {
                            0 => session.change(workouts: value),
                            1 => session.change(pulse: value),
                            _ => session.change(weight: value),
                          }),
                        ),
                      ],
                    ] else if (sets) ...[
                      JourneyTextWidget(
                        copy.sets,
                        33,
                        36,
                        bold: true,
                        tracking: -1.4,
                      ),
                      const SizedBox(height: 14),
                      JourneyTextWidget(
                        copy.guide,
                        16,
                        23,
                        muted: true,
                        tracking: -.31,
                      ),
                      const SizedBox(height: 1),
                      WorkoutRowWidget(
                        image: widget.photos?.bench,
                        title: copy.bench,
                        detail: copy.equipment,
                        onTap: () => explain(
                          copy.bench,
                          '${copy.history} · ${session.previous} ${session.unit} × 8',
                        ),
                      ),
                      const SizedBox(height: 17),
                      WorkoutSetsTableWidget(
                        sets: session.sets,
                        previous: '${session.previous} × 8',
                        unit: session.unit,
                        onChange: (value) =>
                            change(session.change(sets: value)),
                      ),
                      const SizedBox(height: 18),
                      HevyNoticeWidget(
                        message: checked == 0
                            ? copy.missing
                            : checked == 2 && session.sets[1].done
                            ? copy.recorded
                            : copy.count(checked),
                        error: checked == 0,
                      ),
                    ] else ...[
                      JourneyTextWidget(
                        copy.progress,
                        33,
                        36,
                        bold: true,
                        tracking: -1.4,
                      ),
                      const SizedBox(height: 20),
                      JourneyTextWidget(copy.bench, 14, 20, muted: true),
                      if (best != null) ...[
                        JourneyTextWidget(
                          '${best.weight} ${session.unit}',
                          44,
                          51,
                          bold: true,
                          tracking: -1.9,
                        ),
                        JourneyTextWidget(
                          '${copy.best} · ${best.repetitions} ${copy.reps}',
                          14,
                          20,
                          muted: true,
                        ),
                        const SizedBox(height: 30),
                        ReportChartWidget(
                          line: true,
                          values: [
                            .2,
                            .4,
                            .4,
                            .6,
                            .8,
                            .8,
                            (.8 +
                                    (best.weight - session.previous) /
                                        (session.pounds ? 55 : 25))
                                .clamp(.02, 1.0),
                          ],
                          labels: ReportCopy.of(context).axis,
                          description: copy.progress,
                        ),
                        const SizedBox(height: 19),
                        ProfileNoteWidget(
                          icon: Icons.bar_chart,
                          text: copy.difference(
                            best.weight - session.previous,
                            session.unit,
                          ),
                        ),
                      ] else
                        HevyNoticeWidget(message: copy.missing, error: true),
                    ],
                  ],
                ),
              ),
              if (!welcome)
                BaseStepActionsWidget(
                  primary: primary,
                  style: actionStyle,
                  onPressed: disabled ? null : next,
                  secondary: health ? copy.skip : null,
                  onSecondary: skip,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class HevyPermissionWidget extends StatelessWidget {
  const HevyPermissionWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.enabled,
    required this.onChange,
  });
  final String title, detail;
  final bool enabled;
  final IconData icon;
  final ValueChanged<bool> onChange;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChange(!enabled),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 65),
          child: Row(
            children: [
              GymIconWidget(icon, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JourneyTextWidget(title, 16, 21),
                    JourneyTextWidget(
                      detail,
                      14,
                      19,
                      muted: true,
                      tracking: -.26,
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                activeTrackColor: colors.contentPrimary,
                activeThumbColor: colors.contentInverse,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: colors.borderOpaque,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
                onChanged: onChange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
