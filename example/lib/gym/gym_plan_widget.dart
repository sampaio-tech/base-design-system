import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/journey_widget.dart';
import 'gym_copy.dart';
import 'gym_media_widget.dart';
import 'gym_flow_widget.dart';

String clockTime(TimeOfDay time, {int advance = 0}) {
  final minutes = (time.hour * 60 + time.minute - advance) % 1440;
  return "${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}";
}

final class GymToggleWidget extends StatelessWidget {
  const GymToggleWidget({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });
  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      label: label,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: colors.contentPrimary,
        activeThumbColor: colors.contentInverse,
        inactiveTrackColor: colors.backgroundTertiary,
        inactiveThumbColor: colors.backgroundPrimary,
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

final class GymScheduleEditorWidget extends StatefulWidget {
  const GymScheduleEditorWidget({
    super.key,
    required this.slot,
    required this.excluded,
  });
  final GymSlot slot;
  final Set<int> excluded;
  @override
  State<GymScheduleEditorWidget> createState() =>
      _GymScheduleEditorWidgetState();
}

final class _GymScheduleEditorWidgetState
    extends State<GymScheduleEditorWidget> {
  late int day = widget.slot.day;
  late TimeOfDay time = widget.slot.time;
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JourneyTextWidget(copy.entries[6], 22, 28, bold: true),
            for (final (index, label) in copy.days.indexed)
              if (!widget.excluded.contains(index))
                ListTile(
                  selected: index == day,
                  title: Text(label),
                  trailing: index == day ? const Icon(Icons.check) : null,
                  onTap: () => setState(() => day = index),
                ),
            TextButton.icon(
              icon: const Icon(Icons.schedule),
              label: Text(clockTime(time)),
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: time,
                );
                if (mounted && picked != null) setState(() => time = picked);
              },
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, (day: day, time: time)),
              child: Text(MaterialLocalizations.of(context).saveButtonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

final class GymScheduleWidget extends StatelessWidget {
  const GymScheduleWidget({
    super.key,
    required this.slots,
    required this.duration,
    required this.onEdit,
    required this.onDuration,
  });
  final List<GymSlot> slots;
  final int duration;
  final ValueChanged<int> onEdit, onDuration;
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, slot) in slots.indexed) ...[
          if (index > 0) const Divider(height: 1),
          GymLineWidget(
            icon: Icons.check_circle,
            title: copy.days[slot.day],
            trailing: JourneyTextWidget(clockTime(slot.time), 16, 22),
            onTap: () => onEdit(index),
          ),
        ],
        const SizedBox(height: 18),
        JourneyTextWidget(copy.duration, 22, 28, bold: true, tracking: -.8),
        const SizedBox(height: 12),
        BaseUnitSelectorWidget<int>(
          style: const TextStyle(
            fontFamily: 'UberMoveText-Medium',
            fontFamilyFallback: ['Inter'],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          selected: duration,
          onChange: onDuration,
          options: [
            for (final minutes in [30, 45, 60])
              (value: minutes, label: '$minutes min'),
          ],
        ),
      ],
    );
  }
}

final class GymSummaryWidget extends StatelessWidget {
  const GymSummaryWidget({
    super.key,
    required this.slots,
    required this.duration,
    required this.goal,
    required this.location,
    required this.muscles,
    required this.cardio,
    required this.onDetails,
    this.photo,
  });
  final List<GymSlot> slots;
  final int duration, goal, location;
  final Set<int> muscles;
  final bool cardio;
  final ValueChanged<int> onDetails;
  final ImageProvider<Object>? photo;
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    final areas = muscles
        .map((index) => copy.options[2][index].toLowerCase())
        .join(copy.and);
    final last = copy.days[slots.last.day].split('-').first;
    final note =
        '${copy.priority} $areas${cardio ? copy.cardioDay(copy.portuguese ? last.toLowerCase() : last) : ''}.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(
          goal == 0 ? copy.easyGoal : copy.options[0][goal],
          14,
          20,
          muted: true,
        ),
        JourneyTextWidget(copy.frequency, 44, 50, bold: true, tracking: -2.95),
        const SizedBox(height: 1),
        JourneyTextWidget(
          '${copy.options[4][location]} · $duration min ${copy.session}',
          14,
          20,
          muted: true,
          tracking: -.29,
        ),
        const SizedBox(height: 18),
        GymMediaWidget(photo: photo),
        const SizedBox(height: 11),
        for (final (index, slot) in slots.indexed) ...[
          if (index > 0) const Divider(height: 1),
          GymLineWidget(
            icon: const [
              Icons.fitness_center,
              Icons.bolt,
              Icons.monitor_heart,
            ][index],
            title:
                "${copy.days[slot.day].split('-').first} · ${copy.workouts[index]}",
            detail: index == 2 && !cardio
                ? copy.options[0][1]
                : copy.details[index],
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                JourneyTextWidget('$duration min', 16, 22),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
            onTap: () => onDetails(index),
          ),
        ],
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: BaseThemeWidget.of(context).colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const GymIconWidget(Icons.star, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: JourneyTextWidget(
                  note,
                  14,
                  20,
                  muted: true,
                  tracking: -.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class GymRemindersWidget extends StatelessWidget {
  const GymRemindersWidget({
    super.key,
    required this.slots,
    required this.reminder,
    required this.report,
    required this.onReminder,
    required this.onReport,
    required this.onHealth,
  });
  final List<GymSlot> slots;
  final bool reminder, report;
  final ValueChanged<bool> onReminder, onReport;
  final VoidCallback onHealth;
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    final days = [
      for (final slot in slots) copy.days[slot.day].split('-').first,
    ];
    final schedule = copy.portuguese
        ? '${days.first}, ${days[1].toLowerCase()} e ${days.last.toLowerCase()}'
        : '${days.first}, ${days[1]} and ${days.last}';
    return Column(
      children: [
        const SizedBox(height: 18),
        GymLineWidget(
          icon: Icons.schedule,
          title: copy.alert,
          detail: schedule,
          trailing: GymToggleWidget(
            value: reminder,
            label: copy.alert,
            onChanged: onReminder,
          ),
        ),
        const Divider(height: 11),
        GymLineWidget(
          icon: Icons.bar_chart,
          title: copy.weeklyReport,
          detail: copy.sunday,
          trailing: GymToggleWidget(
            value: report,
            label: copy.weeklyReport,
            onChanged: onReport,
          ),
        ),
        GymLineWidget(
          icon: Icons.favorite,
          title: copy.health,
          trailing: const Icon(Icons.chevron_right),
          onTap: onHealth,
        ),
      ],
    );
  }
}
