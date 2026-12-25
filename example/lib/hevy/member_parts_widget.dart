import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import 'member_copy.dart';

final class MemberPersonWidget extends StatelessWidget {
  const MemberPersonWidget({
    super.key,
    required this.name,
    required this.detail,
    required this.onTap,
    this.selected = false,
  });
  final String name, detail;
  final VoidCallback onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xffb8d4ff),
            child: Text(
              name.split(' ').map((word) => word[0]).join(),
              style: const TextStyle(
                color: Color(0xff162645),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JourneyTextWidget(name, 16, 21),
                JourneyTextWidget(detail, 14, 19, muted: true),
              ],
            ),
          ),
          Icon(selected ? Icons.check : Icons.chevron_right, size: 20),
        ],
      ),
    ),
  );
}

final class MemberStatisticsWidget extends StatelessWidget {
  const MemberStatisticsWidget({
    super.key,
    required this.values,
    required this.labels,
  });
  final List<String> values, labels;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, value) in values.indexed) ...[
        if (index > 0)
          SizedBox(
            height: 44,
            child: VerticalDivider(
              width: 1,
              color: BaseThemeWidget.of(context).colors.borderOpaque,
            ),
          ),
        Expanded(
          child: Column(
            children: [
              JourneyTextWidget(
                value,
                20,
                26,
                center: true,
                bold: true,
                tracking: -.85,
              ),
              JourneyTextWidget(
                labels[index],
                14,
                20,
                center: true,
                muted: true,
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

final class MemberNoteWidget extends StatelessWidget {
  const MemberNoteWidget(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: BaseThemeWidget.of(context).colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        if (icon case final symbol?) ...[
          GymIconWidget(symbol, size: 30),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: JourneyTextWidget(
            text,
            14,
            20,
            tracking: -.22,
            muted: icon != null,
          ),
        ),
      ],
    ),
  );
}

final class MemberActionWidget extends StatelessWidget {
  const MemberActionWidget(
    this.label, {
    super.key,
    required this.onPressed,
    required this.style,
  });
  final TextStyle style;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return BasePressButtonWidget(
      style: FilledButton.styleFrom(
        backgroundColor: colors.contentPrimary,
        foregroundColor: colors.contentInverse,
        minimumSize: const Size(0, 56),
        textStyle: style,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

final class MemberFieldWidget extends StatelessWidget {
  const MemberFieldWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.focus,
    this.searchStyle = false,
    required this.onChanged,
    this.onSubmit,
  });
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final FocusNode? focus;
  final bool searchStyle;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmit;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    focusNode: focus,
    style: searchStyle
        ? TextStyle(
            fontFamily: BaseThemeWidget.of(
              context,
            ).typography.familyFor(BaseTextRole.paragraphMedium),
            fontSize: 16,
            letterSpacing: -.4,
            height: 1.32,
          )
        : null,
    onChanged: onChanged,
    onSubmitted: (_) => onSubmit?.call(),
    decoration: InputDecoration(
      isDense: true,
      filled: true,
      fillColor: BaseThemeWidget.of(context).colors.backgroundSecondary,
      hintText: label,
      hintStyle: searchStyle
          ? TextStyle(
              fontFamily: BaseThemeWidget.of(
                context,
              ).typography.familyFor(BaseTextRole.paragraphMedium),
              fontSize: 16,
              letterSpacing: -.4,
              color: BaseThemeWidget.of(context).colors.contentSecondary,
            )
          : null,
      prefixIconConstraints: searchStyle
          ? const BoxConstraints.tightFor(width: 46, height: 48)
          : null,
      prefixIcon: Icon(icon, size: 21),
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(30),
      ),
    ),
  );
}

sealed class _RestStatus {
  const _RestStatus();
}

final class _Running extends _RestStatus {
  const _Running();
}

final class _Paused extends _RestStatus {
  const _Paused();
}

final class _Completed extends _RestStatus {
  const _Completed();
}

final class MemberRestStatusWidget extends StatefulWidget {
  const MemberRestStatusWidget.running({super.key})
    : _status = const _Running();
  const MemberRestStatusWidget.paused({super.key}) : _status = const _Paused();
  const MemberRestStatusWidget.completed({super.key})
    : _status = const _Completed();

  final _RestStatus _status;

  @override
  State<MemberRestStatusWidget> createState() => _MemberRestStatusWidgetState();
}

final class _MemberRestStatusWidgetState extends State<MemberRestStatusWidget> {
  bool announceCompletion = false;

  @override
  void didUpdateWidget(MemberRestStatusWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    announceCompletion =
        oldWidget._status is! _Completed && widget._status is _Completed;
    if (announceCompletion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && announceCompletion) {
          setState(() => announceCompletion = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final (title, hint, icon) = switch (widget._status) {
      _Running() => (copy.restRunning, copy.runningHint, BaseIconData.timer),
      _Paused() => (copy.restPaused, copy.pausedHint, BaseIconData.pause),
      _Completed() => (
        copy.restComplete,
        copy.completedHint,
        BaseIconData.circleCheckFilled,
      ),
    };
    return Semantics(
      container: true,
      excludeSemantics: true,
      liveRegion: announceCompletion,
      label: '$title. $hint',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colors.backgroundSecondary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            BaseIconWidget(
              icon,
              size: 28,
              color: widget._status is _Completed
                  ? colors.positive
                  : colors.accent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JourneyTextWidget(title, 16, 20, strong: true),
                  JourneyTextWidget(hint, 14, 18, muted: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
