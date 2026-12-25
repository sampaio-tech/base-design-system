import 'package:flutter/foundation.dart';

sealed class IntervalStage {
  const IntervalStage();
  static const order = <IntervalStage>[
    WatchRoutines(),
    WatchReady(),
    WatchWarm(),
    WatchWork(),
    WatchRecovery(),
    WatchCool(),
    WatchPause(),
    WatchControls(),
    WatchEnd(),
    WatchDone(),
    WatchTimes(),
    WatchWeek(),
    TimerWelcome(),
    TimerSports(),
    TimerAlerts(),
    TimerHome(),
    TimerReady(),
    TimerEditor(),
    TimerDuration(),
    TimerColors(),
    TimerSettings(),
    TimerWarm(),
    TimerWork(),
    TimerRecovery(),
    TimerPause(),
    TimerCool(),
    TimerDone(),
    TimerHistory(),
    TimerWeek(),
    TimerWidgets(),
    TimerBenefits(),
    TimerCompare(),
    TimerReview(),
  ];
  int get index => order.indexWhere((item) => item.runtimeType == runtimeType);
  bool get watch => this is WatchStage;
  bool get running => this is WatchClock || this is PhoneClock;
}

sealed class WatchStage extends IntervalStage {
  const WatchStage();
}

sealed class WatchClock extends WatchStage {
  const WatchClock();
}

sealed class PhoneClock extends IntervalStage {
  const PhoneClock();
}

final class WatchRoutines extends WatchStage {
  const WatchRoutines();
}

final class WatchReady extends WatchStage {
  const WatchReady();
}

final class WatchWarm extends WatchClock {
  const WatchWarm();
}

final class WatchWork extends WatchClock {
  const WatchWork();
}

final class WatchRecovery extends WatchClock {
  const WatchRecovery();
}

final class WatchCool extends WatchClock {
  const WatchCool();
}

final class WatchPause extends WatchClock {
  const WatchPause();
}

final class WatchControls extends WatchStage {
  const WatchControls();
}

final class WatchEnd extends WatchStage {
  const WatchEnd();
}

final class WatchDone extends WatchStage {
  const WatchDone();
}

final class WatchTimes extends WatchStage {
  const WatchTimes();
}

final class WatchWeek extends WatchStage {
  const WatchWeek();
}

final class TimerWelcome extends IntervalStage {
  const TimerWelcome();
}

final class TimerSports extends IntervalStage {
  const TimerSports();
}

final class TimerAlerts extends IntervalStage {
  const TimerAlerts();
}

final class TimerHome extends IntervalStage {
  const TimerHome();
}

final class TimerReady extends IntervalStage {
  const TimerReady();
}

final class TimerEditor extends IntervalStage {
  const TimerEditor();
}

final class TimerDuration extends IntervalStage {
  const TimerDuration();
}

final class TimerColors extends IntervalStage {
  const TimerColors();
}

final class TimerSettings extends IntervalStage {
  const TimerSettings();
}

final class TimerWarm extends PhoneClock {
  const TimerWarm();
}

final class TimerWork extends PhoneClock {
  const TimerWork();
}

final class TimerRecovery extends PhoneClock {
  const TimerRecovery();
}

final class TimerPause extends PhoneClock {
  const TimerPause();
}

final class TimerCool extends PhoneClock {
  const TimerCool();
}

final class TimerDone extends IntervalStage {
  const TimerDone();
}

final class TimerHistory extends IntervalStage {
  const TimerHistory();
}

final class TimerWeek extends IntervalStage {
  const TimerWeek();
}

final class TimerWidgets extends IntervalStage {
  const TimerWidgets();
}

final class TimerBenefits extends IntervalStage {
  const TimerBenefits();
}

final class TimerCompare extends IntervalStage {
  const TimerCompare();
}

final class TimerReview extends IntervalStage {
  const TimerReview();
}

sealed class Phase {
  const Phase();
  static const order = <Phase>[
    Warmup(),
    Effort(),
    Recovery(),
    Cooldown(),
    BetweenCycles(),
  ];
  int get index => order.indexWhere((item) => item.runtimeType == runtimeType);
}

final class Warmup extends Phase {
  const Warmup();
}

final class Effort extends Phase {
  const Effort();
}

final class Recovery extends Phase {
  const Recovery();
}

final class Cooldown extends Phase {
  const Cooldown();
}

final class BetweenCycles extends Phase {
  const BetweenCycles();
}

String clockText(int seconds) =>
    "${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}";
typedef Segment = ({
  Phase phase,
  int round,
  int cycle,
  int start,
  int duration,
});

@immutable
sealed class IntervalData {
  const IntervalData();
}

final class IntervalPreferences extends IntervalData {
  const IntervalPreferences()
    : sports = const {0, 1},
      switches = const {0, 1, 4},
      sound = 0;
  const IntervalPreferences._(this.sports, this.switches, this.sound);

  final Set<int> sports;
  final Set<int> switches;
  final int sound;

  static Set<int> _toggle(Set<int> values, int index) => Set.unmodifiable(
    values.contains(index) ? ({...values}..remove(index)) : {...values, index},
  );

  IntervalPreferences toggleSport(int index) =>
      IntervalPreferences._(_toggle(sports, index), switches, sound);

  IntervalPreferences toggleSwitch(int index) =>
      IntervalPreferences._(sports, _toggle(switches, index), sound);

  IntervalPreferences selectSound(int index) =>
      IntervalPreferences._(sports, switches, index);
}

final class IntervalColorSettings extends IntervalData {
  const IntervalColorSettings()
    : palette = const [0, 1, 2, 3, 4],
      appearance = 2;
  const IntervalColorSettings._(this.palette, this.appearance);

  final List<int> palette;
  final int appearance;

  IntervalColorSettings rotate(int phase) => IntervalColorSettings._(
    List.unmodifiable([
      for (final (index, color) in palette.indexed)
        index == phase && index < 4 ? (color + 1) % 4 : color,
    ]),
    appearance,
  );

  IntervalColorSettings select(int value) =>
      IntervalColorSettings._(palette, value);
}

final class Routine extends IntervalData {
  const Routine(
    this.name, {
    this.sport,
    this.rounds = 8,
    this.cycles = 2,
    this.warm = 20,
    this.work = 20,
    this.rest = 10,
    this.cool = 20,
    this.gap = 0,
  }) : assert(
         rounds > 0 &&
             cycles > 0 &&
             work > 0 &&
             warm >= 0 &&
             cool >= 0 &&
             gap >= 0 &&
             rest >= 0,
       );
  final String name;
  final int? sport;
  final int rounds, cycles, warm, work, rest, cool, gap;
  int get count => rounds * cycles;
  int get total => warm + cool + count * (work + rest) + (cycles - 1) * gap;
  int seconds(Phase phase) => switch (phase) {
    Warmup() => warm,
    Effort() => work,
    Recovery() => rest,
    Cooldown() => cool,
    BetweenCycles() => gap,
  };
  Routine edit({
    String? name,
    int? rounds,
    int? cycles,
    Phase? phase,
    int? seconds,
  }) => Routine(
    name ?? this.name,
    sport: sport,
    rounds: rounds ?? this.rounds,
    cycles: cycles ?? this.cycles,
    warm: phase is Warmup ? seconds! : warm,
    work: phase is Effort ? seconds! : work,
    rest: phase is Recovery ? seconds! : rest,
    cool: phase is Cooldown ? seconds! : cool,
    gap: phase is BetweenCycles ? seconds! : gap,
  );
  List<Segment> get segments {
    final result = <Segment>[];
    int start = 0;
    void add(Phase phase, int round, int cycle) {
      final duration = seconds(phase);
      if (duration == 0) return;
      result.add((
        phase: phase,
        round: round,
        cycle: cycle,
        start: start,
        duration: duration,
      ));
      start += duration;
    }

    add(const Warmup(), 1, 1);
    for (int cycle = 1; cycle <= cycles; cycle++) {
      for (int round = 1; round <= rounds; round++) {
        add(const Effort(), round, cycle);
        add(const Recovery(), round, cycle);
      }
      if (cycle < cycles) add(const BetweenCycles(), rounds, cycle);
    }
    add(const Cooldown(), rounds, cycles);
    return List.unmodifiable(result);
  }
}

final class IntervalRun extends IntervalData {
  factory IntervalRun(
    Routine routine, {
    int elapsed = 0,
    bool paused = false,
  }) => IntervalRun._(
    routine,
    routine.segments,
    elapsed.clamp(0, routine.total),
    paused,
  );
  const IntervalRun._(this.routine, this.sequence, this.elapsed, this.paused);
  final Routine routine;
  final List<Segment> sequence;
  final int elapsed;
  final bool paused;
  bool get finished => elapsed == routine.total;
  int get position => sequence.lastIndexWhere((s) => s.start <= elapsed);
  Segment get current => sequence[position];
  Segment? get next =>
      position + 1 < sequence.length ? sequence[position + 1] : null;
  int get left => current.start + current.duration - elapsed;
  IntervalRun seek(int value, {bool? hold}) => IntervalRun._(
    routine,
    sequence,
    value.clamp(0, routine.total),
    hold ?? paused,
  );
  IntervalRun advance(int seconds, {bool pauseOnRest = false}) {
    if (paused || finished || seconds <= 0) return this;
    final target = elapsed + seconds;
    if (pauseOnRest) {
      for (final segment in sequence.skip(position + 1)) {
        if (segment.start > target) break;
        if (segment.phase is Recovery || segment.phase is BetweenCycles) {
          return seek(segment.start, hold: true);
        }
      }
    }
    return seek(target);
  }

  IntervalRun toggle() => seek(elapsed, hold: !paused);
  IntervalRun skip() => seek(elapsed + left);
  IntervalRun previous() =>
      seek(position == 0 ? 0 : sequence[position - 1].start);
  IntervalRun reset() => seek(0, hold: false);
}
