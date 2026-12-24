import 'package:flutter/material.dart';
import '../gym/workout_log.dart';
import 'hevy_stage.dart';
import 'member_copy.dart';

@immutable
sealed class Membership {
  const Membership();
  static const choices = <Membership>[
    MonthlyMembership(),
    AnnualMembership(),
    LifetimeMembership(),
  ];
  int get position => choices.indexOf(this);
}

final class MonthlyMembership extends Membership {
  const MonthlyMembership();
}

final class AnnualMembership extends Membership {
  const AnnualMembership();
}

final class LifetimeMembership extends Membership {
  const LifetimeMembership();
}

@immutable
sealed class MemberActivity {
  const MemberActivity();
}

final class Movement extends MemberActivity {
  const Movement(this.index, this.weight, this.repetitions);
  final int index, weight, repetitions;
  static const bench = Movement(0, 60, 8),
      row = Movement(1, 40, 10),
      curl = Movement(2, 20, 10),
      pull = Movement(3, 0, 6);
  static const upper = [bench, row, curl],
      lower = [
        Movement(4, 60, 10),
        Movement(5, 20, 10),
        Movement(6, 90, 10),
        Movement(7, 30, 12),
      ],
      home = [Movement(8, 0, 12), pull, Movement(9, 0, 1)];
  ImageProvider<Object>? image(HevyPhotos? photos) => switch (index) {
    0 => photos?.bench,
    1 => photos?.row,
    2 => photos?.curl,
    3 => photos?.welcome,
    _ => null,
  };
  int load(String unit, [int offset = 0]) =>
      ((weight + offset) * (unit == 'lb' ? 2.20462262 : 1)).round();
  String detail(MemberCopy copy, String unit) =>
      '3 × $repetitions · ${weight == 0 ? copy.body : "${load(unit)} $unit"}';
}

final class Routine extends MemberActivity {
  const Routine._(this.name, this.moves);
  factory Routine(String name, Iterable<Movement> moves) =>
      Routine._(name, List.unmodifiable(moves));
  final String name;
  final List<Movement> moves;
}

typedef LoggedMovement = ({Movement move, List<WorkSet> sets});

final class MemberWorkout extends MemberActivity {
  const MemberWorkout._(this.name, this.entries);
  factory MemberWorkout(String name, Iterable<LoggedMovement> entries) =>
      MemberWorkout._(
        name,
        List.unmodifiable(
          entries.map(
            (entry) => (
              move: entry.move,
              sets: List<WorkSet>.unmodifiable(entry.sets),
            ),
          ),
        ),
      );
  factory MemberWorkout.start(
    Routine routine,
    String unit, {
    int completed = 0,
  }) => MemberWorkout(routine.name, [
    for (final (index, move) in routine.moves.indexed)
      (
        move: move,
        sets: [
          for (int set = 0; set < 3; set++)
            (
              weight: move.load(unit),
              repetitions: move.repetitions,
              done: index * 3 + set < completed,
            ),
        ],
      ),
  ]);
  final String name;
  final List<LoggedMovement> entries;
  Iterable<WorkSet> get completed =>
      entries.expand((entry) => entry.sets).where((set) => set.done);
  int get volume =>
      completed.fold(0, (sum, item) => sum + item.weight * item.repetitions);
  MemberWorkout update(int index, List<WorkSet> sets) => MemberWorkout(
    name,
    [...entries]..[index] = (move: entries[index].move, sets: sets),
  );
  MemberWorkout add(Movement move, String unit) => MemberWorkout(name, [
    ...entries,
    (
      move: move,
      sets: [
        (weight: move.load(unit), repetitions: move.repetitions, done: false),
      ],
    ),
  ]);
}

String grouped(int value, MemberCopy copy) => value.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (match) => '${match[1]}${copy.portuguese ? "." : ","}',
);

@immutable
sealed class CommunityMember {
  const CommunityMember(this.name, this.initials);
  final String name, initials;
}

final class CommunityAuthor extends CommunityMember {
  const CommunityAuthor() : super('Ana Martins', 'AM');
}

final class CommunityRunner extends CommunityMember {
  const CommunityRunner() : super('Bruno Reis', 'BR');
}

final class CommunityViewer extends CommunityMember {
  const CommunityViewer() : super('Lucas Costa', 'LC');
}

typedef CommunityComment = ({
  CommunityMember author,
  String time,
  String text,
  bool reply,
});

List<CommunityComment> workoutConversation(
  MemberCopy copy,
  List<String> replies,
) => List<CommunityComment>.unmodifiable([
  (
    author: const CommunityAuthor(),
    time: copy.today,
    text: copy.post,
    reply: false,
  ),
  (
    author: const CommunityViewer(),
    time: copy.minutesAgo(10),
    text: copy.question,
    reply: false,
  ),
  (
    author: const CommunityAuthor(),
    time: copy.minutesAgo(5),
    text: copy.answer,
    reply: true,
  ),
  for (final text in replies)
    (author: const CommunityViewer(), time: copy.now, text: text, reply: false),
]);
