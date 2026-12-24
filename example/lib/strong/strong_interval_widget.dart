import 'dart:async';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/training_copy.dart';
import '../hevy/member_activity.dart';
import '../hevy/member_copy.dart';
import 'strong_copy.dart';
import 'strong_entry_widget.dart';
import 'strong_session_widget.dart';

final class StrongIntervalWidget extends StatefulWidget {
  const StrongIntervalWidget({
    super.key,
    required this.entry,
    required this.duration,
    required this.initial,
    required this.image,
    required this.onResume,
  });
  final LoggedMovement entry;
  final int duration, initial;
  final ImageProvider<Object>? image;
  final VoidCallback onResume;

  @override
  State<StrongIntervalWidget> createState() => _StrongIntervalWidgetState();
}

final class _StrongIntervalWidgetState extends State<StrongIntervalWidget> {
  late int remaining = widget.initial;
  Timer? timer;
  bool get running => timer?.isActive ?? false;

  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    var last = 0;
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      adjust(last - tick.tick);
      last = tick.tick;
    });
  }

  void adjust(int seconds) {
    setState(() {
      remaining = (remaining + seconds).clamp(0, 3599).toInt();
      if (remaining == 0) timer?.cancel();
    });
  }

  void toggle() {
    setState(() {
      if (running) {
        timer?.cancel();
      } else {
        if (remaining == 0) remaining = widget.duration;
        start();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SessionPalette.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final copy = StrongCopy.of(context);
    final member = MemberCopy.of(context);
    final training = TrainingCopy.of(context);
    final sets = widget.entry.sets;
    final index = sets.indexWhere((item) => !item.done);
    if (index < 0) return const SizedBox.shrink();
    final item = sets[index];
    final reduced = MediaQuery.disableAnimationsOf(context);
    final progress = (remaining / widget.duration).clamp(0.0, 1.0).toDouble();
    final adjustments = TextButton.styleFrom(
      foregroundColor: colors.contentPrimary,
      backgroundColor: palette.surface,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      textStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Center(
          child: SizedBox.square(
            dimension: 248,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: ExcludeSemantics(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: progress, end: progress),
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        builder: (context, value, child) =>
                            CircularProgressIndicator(
                              value: value,
                              strokeWidth: 14,
                              strokeCap: StrokeCap.round,
                              backgroundColor: palette.rule,
                              color: palette.action,
                            ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timerLabel(remaining),
                          style: const TextStyle(
                            fontFamily: 'RecipeAction',
                            fontWeight: FontWeight.w800,
                            fontSize: 58,
                            letterSpacing: -2,
                          ),
                        ),
                        Text(
                          '${member.outOf} ${timerLabel(widget.duration)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 33),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextButton(
                style: adjustments,
                onPressed: () => adjust(-15),
                child: const Text('−15 s', textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  foregroundColor: colors.backgroundPrimary,
                  backgroundColor: colors.contentPrimary,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: BaseIconWidget(
                  running ? BaseIconData.pause : BaseIconData.play,
                  color: colors.backgroundPrimary,
                  size: 18,
                ),
                label: Text(
                  running ? training.pause : training.play,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: toggle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextButton(
                style: adjustments,
                onPressed: () => adjust(15),
                child: const Text('+15 s', textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
        const SizedBox(height: 33),
        Text(
          member.next,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 7),
        StrongMovementWidget(
          image: widget.image,
          title: copy.names[widget.entry.move.index],
          detail:
              '${training.set} ${index + 1} ${training.outOf} ${sets.length}',
          load: '${item.weight} kg × ${item.repetitions}',
          onTap: widget.onResume,
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            color: palette.hint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              BaseIconWidget(
                BaseIconData.clock,
                color: palette.action,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  liveRegion: remaining == 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        remaining == 0 ? copy.intervalComplete : copy.atZero,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        copy.intervalHint,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
