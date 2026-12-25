import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../gym/gym_media_widget.dart';
import '../gym/training_media_widget.dart';
import '../journey/journey_widget.dart';
import '../hevy/member_parts_widget.dart';
import 'interval_data.dart';
import 'interval_copy.dart';
import 'interval_parts_widget.dart';

final class IntervalSetupWidget extends StatelessWidget {
  const IntervalSetupWidget({
    super.key,
    required this.stage,
    required this.sports,
    required this.select,
    required this.switches,
    required this.toggle,
    required this.sound,
    required this.setSound,
    required this.open,
    required this.explain,
    required this.draft,
    required this.advanced,
    required this.setMode,
    required this.field,
    required this.choose,
    required this.phase,
    required this.duration,
    required this.setDuration,
    required this.palette,
    required this.rotate,
    required this.appearance,
    required this.setAppearance,
  });
  final IntervalStage stage;
  final Set<int> sports, switches;
  final ValueChanged<int> select,
      toggle,
      setSound,
      setMode,
      field,
      setDuration,
      rotate,
      setAppearance;
  final int sound, duration, appearance;
  final List<int> palette;
  final ValueChanged<IntervalStage> open;
  final ValueChanged<String> explain;
  final ValueChanged<Phase> choose;
  final Routine draft;
  final bool advanced;
  final Phase phase;
  @override
  Widget build(BuildContext context) {
    final c = IntervalCopy.of(context),
        s = stage,
        settings = s is TimerSettings;
    final trial = draft.edit(phase: phase, seconds: duration);
    const seconds = [10, 20, 30, 45];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s is TimerSports) ...[
          JourneyTextWidget(c.choose, 16, 23, muted: true),
          const SizedBox(height: 26),
          for (final (i, name) in c.sports.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SportChoiceWidget(
                name,
                [
                  Icons.bolt,
                  Icons.directions_run,
                  Icons.monitor_heart,
                  Icons.water_drop,
                  Icons.local_fire_department,
                ][i],
                sports.contains(i),
                () => select(i),
              ),
            ),
        ],
        if (settings || s is TimerAlerts) ...[
          if (settings) const SizedBox(height: 7),
          if (settings)
            JourneyTextWidget(c.during, 22, 28, bold: true, tracking: -.9),
          if (settings) const SizedBox(height: 13),
          for (final i in settings ? [0, 1, 3, 4] : [0, 1, 2])
            IntervalRowWidget(
              settings && i == 0 ? c.sound : c.toggles[i],
              icon: [
                Icons.mic,
                Icons.bolt,
                Icons.description,
                Icons.nightlight,
                Icons.star,
              ][i],
              detail: settings && i < 2
                  ? (i == 0 ? c.sounds[sound] : c.change)
                  : c.details[i],
              height: 66,
              onTap: () => toggle(i),
              trailing: Switch.adaptive(
                inactiveThumbColor: BaseThemeWidget.of(
                  context,
                ).colors.backgroundPrimary,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
                value: switches.contains(i),
                activeTrackColor: BaseThemeWidget.of(
                  context,
                ).colors.contentPrimary,
                activeThumbColor: BaseThemeWidget.of(
                  context,
                ).colors.backgroundPrimary,
                onChanged: (_) => toggle(i),
              ),
            ),
          SizedBox(height: settings ? 19 : 23),
          JourneyTextWidget(
            settings ? c.connections : c.tone,
            22,
            28,
            bold: true,
            tracking: -.85,
          ),
          if (settings) ...[
            const SizedBox(height: 11),
            IntervalRowWidget(
              c.health,
              icon: Icons.monitor_heart,
              value: c.noAccess,
              arrow: true,
              onTap: () => explain(c.health),
            ),
            IntervalRowWidget(
              'Apple Watch',
              icon: Icons.show_chart,
              value: c.watchPreview,
              arrow: true,
              onTap: () => open(const WatchRoutines()),
            ),
            IntervalRowWidget(
              'Playlist',
              icon: Icons.description,
              value: c.playlistSample,
              arrow: true,
              onTap: () => explain(c.playlist),
            ),
            IntervalRowWidget(
              'Interval Timer Pro',
              icon: Icons.star,
              arrow: true,
              onTap: () => open(const TimerBenefits()),
            ),
          ] else ...[
            const SizedBox(height: 10),
            for (final (i, name) in c.sounds.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BaseOptionCardWidget(
                  label: name,
                  leading: GymIconWidget(
                    i == 0 ? Icons.monitor_heart : Icons.star,
                    size: 32,
                  ),
                  style: const BaseSoftRadioOptionCardStyle(),
                  selected: sound == i,
                  onPressed: () => setSound(i),
                ),
              ),
            const SizedBox(height: 12),
            MemberNoteWidget(c.healthNote, icon: Icons.favorite),
          ],
        ],
        if (s is TimerEditor) ...[
          TrainingSegmentsWidget(
            labels: c.modes,
            index: advanced ? 1 : 0,
            onSelect: setMode,
          ),
          const SizedBox(height: 18),
          for (final i in [0, 1, if (advanced) 2])
            IntervalRowWidget(
              [c.name, c.per, c.cycles][i],
              value: [draft.name, '${draft.rounds}', '${draft.cycles}'][i],
              icon: [
                Icons.description,
                Icons.bar_chart,
                Icons.monitor_heart,
              ][i],
              arrow: true,
              onTap: () => field(i),
            ),
          for (final item in Phase.order)
            if (advanced || item is Effort || item is Recovery)
              IntervalRowWidget(
                c.phases[item.index],
                color: item.index == 4
                    ? null
                    : phaseColors[palette[item.index]],
                icon: item.index == 4 ? Icons.nightlight : null,
                value: clockText(draft.seconds(item)),
                arrow: true,
                onTap: () => choose(item),
              ),
        ],
        if (s is TimerDuration) ...[
          JourneyTextWidget(c.scope(draft.rounds), 16, 23, muted: true),
          const SizedBox(height: 31),
          Row(
            children: [
              for (final i in [-1, 0, 1])
                if (i == 0)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: JourneyTextWidget(
                        clockText(duration),
                        54,
                        68,
                        bold: true,
                        tracking: -2,
                      ),
                    ),
                  )
                else
                  IconButton.filledTonal(
                    tooltip: i < 0 ? '−' : '+',
                    style: IconButton.styleFrom(
                      backgroundColor: BaseThemeWidget.of(
                        context,
                      ).colors.backgroundSecondary,
                      foregroundColor: BaseThemeWidget.of(
                        context,
                      ).colors.contentPrimary,
                      minimumSize: const Size.square(48),
                    ),
                    onPressed: () => setDuration(duration + i),
                    icon: Icon(i < 0 ? Icons.remove : Icons.add),
                  ),
            ],
          ),
          const SizedBox(height: 29),
          TrainingSegmentsWidget(
            labels: [for (final value in seconds) '$value s'],
            index: seconds.indexOf(duration),
            onSelect: (i) => setDuration(seconds[i]),
          ),
          const SizedBox(height: 19),
          JourneyTextWidget(c.sample, 22, 30, bold: true, tracking: -.9),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final i in [1, 2])
                if (trial.seconds(Phase.order[i]) > 0)
                  Expanded(
                    flex: trial.seconds(Phase.order[i]),
                    child: Container(
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: phaseColors[palette[i]],
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 14),
          for (final i in [1, 2])
            IntervalRowWidget(
              c.phases[i],
              color: phaseColors[palette[i]],
              value: '${trial.seconds(Phase.order[i])} s',
            ),
          const SizedBox(height: 19),
          MemberNoteWidget(
            c.estimate(trial.cycles, trial.total),
            icon: Icons.check_circle,
          ),
        ],
        if (s is TimerColors) ...[
          ClockFaceWidget(IntervalRun(draft, elapsed: draft.warm), [
            for (final i in palette) phaseColors[i],
          ], preview: true),
          const SizedBox(height: 18),
          for (int i = 0; i < 4; i++)
            IntervalRowWidget(
              c.phases[i],
              color: phaseColors[palette[i]],
              value: c.palette[palette[i]],
              arrow: true,
              onTap: () => rotate(i),
            ),
          const SizedBox(height: 19),
          TrainingSegmentsWidget(
            labels: c.appearance,
            index: appearance,
            onSelect: setAppearance,
          ),
        ],
      ],
    );
  }
}

final class SportChoiceWidget extends StatelessWidget {
  const SportChoiceWidget(
    this.label,
    this.icon,
    this.selected,
    this.press, {
    super.key,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback press;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      checked: selected,
      button: true,
      child: InkWell(
        onTap: press,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : BaseMotion.short.duration,
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected
                ? colors.backgroundPrimary
                : colors.backgroundSecondary,
            border: Border.all(
              color: selected ? colors.contentPrimary : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              GymIconWidget(icon, size: 34),
              const SizedBox(width: 14),
              Expanded(child: JourneyTextWidget(label, 16, 22)),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : BaseMotion.short.duration,
                child: Icon(
                  selected ? Icons.check_box : Icons.check_box_outline_blank,
                  key: ValueKey(selected),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
