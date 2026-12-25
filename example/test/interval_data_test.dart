import 'package:flutter_test/flutter_test.dart';
import 'package:base_design_system_example/interval/interval_data.dart';
import 'package:base_design_system_example/server_life/server_stage.dart';

void main() {
  test('Tabata has exact phase boundaries and cycles', () {
    final run = IntervalRun(const Routine('Tabata'));
    expect(run.routine.total, 520);
    expect(run.advance(88).left, 12);
    expect(run.advance(104).current.phase, isA<Recovery>());
    expect(run.advance(260).current.cycle, 2);
    expect(run.advance(505).left, 15);
    expect(run.advance(1000).finished, isTrue);
    expect(run.advance(20).toggle().advance(99).elapsed, 20);
    expect(run.advance(20).skip().previous().elapsed, 20);
    expect(run.advance(520).reset().elapsed, 0);
  });
  test('rest guard, skipped phases and custom cycle gap', () {
    final run = IntervalRun(
      const Routine(
        'Sprint',
        warm: 0,
        cool: 0,
        rest: 0,
        gap: 5,
        rounds: 1,
        cycles: 2,
      ),
    );
    expect(run.sequence.length, 3);
    final stop = run.advance(100, pauseOnRest: true);
    expect(stop.paused, isTrue);
    expect(stop.elapsed, 20);
    expect(stop.toggle().advance(25).finished, isTrue);
  });
  test('overnight shifts, excessive or negative breaks and exact cents', () {
    final shift = Shift(
      day: DateTime(2026),
      job: const ServiceJob(role: 'Server'),
      start: 1380,
      end: 60,
      pause: 30,
    );
    expect(shift.minutes, 90);
    expect(shift.change(pause: 121).minutes, 0);
    final invalidBreak = shift.change(pause: -1);
    expect(invalidBreak.minutes, 0);
    expect(invalidBreak.canSave, isFalse);
    expect(invalidBreak.wage, 0);
    expect(shift.change(end: 1380).minutes, 0);
    expect(const TipEntry(digits: '999999.99').cents, 99999999);
    expect(const TipEntry(digits: '.01').cents, 1);
    expect(const TipEntry(digits: '9.1').cents, 910);
    expect(const TipEntry(digits: '').cents, 0);
    expect(const TipEntry(digits: '0.29').press('1').cents, 29);
    expect(ShiftBook([shift, shift]).trend, [.5, 1.0]);
  });
}
