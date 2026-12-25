import 'package:flutter/material.dart';

@immutable
sealed class ServerStage {
  const ServerStage();
  static const order = <ServerStage>[
    ServerWelcome(),
    ServerProfile(),
    ServerFields(),
    ServerJob(),
    ServerAccount(),
    ServerReminders(),
    ServerCalendar(),
    ServerShifts(),
    ServerDetail(),
    ServerHours(),
    ServerTips(),
    ServerReview(),
    ServerForecast(),
    ServerSimulation(),
    ServerGoals(),
    ServerTotals(),
    ServerCompare(),
    ServerAverages(),
    ServerPayment(),
    ServerSchedule(),
    ServerMore(),
    ServerBenefits(),
    ServerComparison(),
    ServerSubscription(),
  ];
  int get position =>
      order.indexWhere((item) => item.runtimeType == runtimeType);
}

final class ServerWelcome extends ServerStage {
  const ServerWelcome();
}

final class ServerProfile extends ServerStage {
  const ServerProfile();
}

final class ServerFields extends ServerStage {
  const ServerFields();
}

final class ServerJob extends ServerStage {
  const ServerJob();
}

final class ServerAccount extends ServerStage {
  const ServerAccount();
}

final class ServerReminders extends ServerStage {
  const ServerReminders();
}

final class ServerCalendar extends ServerStage {
  const ServerCalendar();
}

final class ServerShifts extends ServerStage {
  const ServerShifts();
}

final class ServerDetail extends ServerStage {
  const ServerDetail();
}

final class ServerHours extends ServerStage {
  const ServerHours();
}

final class ServerTips extends ServerStage {
  const ServerTips();
}

final class ServerReview extends ServerStage {
  const ServerReview();
}

final class ServerForecast extends ServerStage {
  const ServerForecast();
}

final class ServerSimulation extends ServerStage {
  const ServerSimulation();
}

final class ServerGoals extends ServerStage {
  const ServerGoals();
}

final class ServerTotals extends ServerStage {
  const ServerTotals();
}

final class ServerCompare extends ServerStage {
  const ServerCompare();
}

final class ServerAverages extends ServerStage {
  const ServerAverages();
}

final class ServerPayment extends ServerStage {
  const ServerPayment();
}

final class ServerSchedule extends ServerStage {
  const ServerSchedule();
}

final class ServerMore extends ServerStage {
  const ServerMore();
}

final class ServerBenefits extends ServerStage {
  const ServerBenefits();
}

final class ServerComparison extends ServerStage {
  const ServerComparison();
}

final class ServerSubscription extends ServerStage {
  const ServerSubscription();
}

typedef ServerPhotos = ({
  ImageProvider<Object>? google,
  ImageProvider<Object>? facebook,
});

@immutable
sealed class ServiceData {
  const ServiceData();
}

final class ReminderPreference extends ServiceData {
  const ReminderPreference.example({this.enabled = true})
    : minute = 1395,
      groups = const {0, 1};

  const ReminderPreference._(this.enabled, this.minute, this.groups);

  final bool enabled;
  final int minute;
  final Set<int> groups;

  bool get canSave => !enabled || groups.isNotEmpty;

  ReminderPreference withEnabled(bool value) =>
      ReminderPreference._(value, minute, groups);

  ReminderPreference withTime(int value) =>
      !enabled || value < 0 || value >= 1440
      ? this
      : ReminderPreference._(enabled, value, groups);

  ReminderPreference toggleGroup(int index) {
    if (!enabled || index < 0 || index >= 3) return this;
    final next = {...groups};
    if (!next.add(index)) next.remove(index);
    return ReminderPreference._(enabled, minute, Set.unmodifiable(next));
  }
}

final class ServiceJob extends ServiceData {
  const ServiceJob({
    this.location = 'Bistrô Central',
    required this.role,
    this.rate = 1500,
    this.cycle = 0,
  });
  final String location, role;
  final int rate, cycle;
  ServiceJob change({String? location, String? role, int? rate, int? cycle}) =>
      ServiceJob(
        location: location ?? this.location,
        role: role ?? this.role,
        rate: rate ?? this.rate,
        cycle: cycle ?? this.cycle,
      );
}

sealed class TipField {
  const TipField();
  static const choices = <TipField>[CashTips(), CardTips(), TeamShare()];
  int get index => choices.indexOf(this);
}

final class CashTips extends TipField {
  const CashTips();
}

final class CardTips extends TipField {
  const CardTips();
}

final class TeamShare extends TipField {
  const TeamShare();
}

final class Shift extends ServiceData {
  const Shift({
    required this.day,
    required this.job,
    this.dinner = true,
    this.recordsHours = true,
    this.start = 1020,
    this.end = 1380,
    this.pause = 0,
    this.cash = 6000,
    this.card = 12000,
    this.share = 1000,
    this.distance = 0,
    this.note = '',
  });
  final DateTime day;
  final ServiceJob job;
  final bool dinner, recordsHours;
  final String note;
  final int start, end, pause, cash, card, share, distance;
  factory Shift.newEntry({
    required DateTime day,
    required ServiceJob job,
    required bool recordsHours,
  }) => Shift(
    day: day,
    job: job,
    recordsHours: recordsHours,
    start: recordsHours ? 1020 : 0,
    end: recordsHours ? 1380 : 0,
    cash: 0,
    card: 0,
    share: 0,
  );

  int get minutes {
    if (!recordsHours ||
        start < 0 ||
        start >= 1440 ||
        end < 0 ||
        end >= 1440 ||
        pause < 0) {
      return 0;
    }
    final elapsed = (end - start) % 1440;
    return pause < elapsed ? elapsed - pause : 0;
  }

  bool get validTime => !recordsHours || minutes > 0;
  bool get canSave =>
      validTime && net >= 0 && (recordsHours || cash + card > 0);
  int get wage => (job.rate * minutes / 60).round();
  int get net => cash + card - share;
  int get income => net + wage;
  int get hourly => minutes > 0 ? (income * 60 / minutes).round() : 0;
  int amount(TipField field) => switch (field) {
    CashTips() => cash,
    CardTips() => card,
    TeamShare() => share,
  };
  Shift update(TipField field, int value) => switch (field) {
    CashTips() => change(cash: value),
    CardTips() => change(card: value),
    TeamShare() => change(share: value),
  };
  Shift change({
    DateTime? day,
    ServiceJob? job,
    bool? dinner,
    int? start,
    int? end,
    int? pause,
    int? cash,
    int? card,
    int? share,
    int? distance,
    String? note,
  }) => Shift(
    day: day ?? this.day,
    job: job ?? this.job,
    dinner: dinner ?? this.dinner,
    recordsHours: recordsHours,
    start: start ?? this.start,
    end: end ?? this.end,
    pause: pause ?? this.pause,
    cash: cash ?? this.cash,
    card: card ?? this.card,
    share: share ?? this.share,
    distance: distance ?? this.distance,
    note: note ?? this.note,
  );
}

final class ShiftBook extends ServiceData {
  const ShiftBook._(this.items);
  factory ShiftBook(Iterable<Shift> source) => ShiftBook._(
    List.unmodifiable(source.toList()..sort((a, b) => b.day.compareTo(a.day))),
  );
  factory ShiftBook.sample(ServiceJob job, {String note = ''}) => ShiftBook([
    for (final (day, total) in const [
      (2, 180),
      (3, 210),
      (5, 240),
      (6, 300),
      (7, 210),
      (9, 200),
      (10, 220),
      (12, 260),
      (13, 320),
      (14, 260),
    ])
      Shift(
        day: DateTime(2026, 6, day),
        job: job,
        dinner: day % 7 < 2 || day % 7 > 4,
        start: day % 7 == 2 || day % 7 == 3 ? 600 : 1020,
        end: day % 7 == 2 || day % 7 == 3 ? 960 : 1380,
        card: total * 100 - 14000,
        note: note,
      ),
  ]);
  final List<Shift> items;
  bool get spansYears =>
      items.isNotEmpty && items.last.day.year != items.first.day.year;
  int get income => items.fold(0, (sum, item) => sum + item.income);
  int get minutes => items.fold(0, (sum, item) => sum + item.minutes);
  bool get hasCompleteHours =>
      items.isNotEmpty && items.every((item) => item.minutes > 0);
  int get wages => items.fold(0, (sum, item) => sum + item.wage);
  int get hourly {
    final duration = minutes;
    if (duration == 0) return 0;
    final earnings = items.fold<int>(
      0,
      (sum, item) => item.minutes > 0 ? sum + item.income : sum,
    );
    return (earnings * 60 / duration).round();
  }

  int get average => items.isEmpty ? 0 : (income / items.length).round();
  ShiftBook filter(bool Function(Shift) test) => ShiftBook(items.where(test));
  ShiftBook save(Shift value, {Shift? replacing}) =>
      ShiftBook([...items.where((item) => item != replacing), value]);
  ShiftBook month(DateTime date) => filter(
    (item) => item.day.year == date.year && item.day.month == date.month,
  );

  static DateTime periodStart(DateTime date, int size) => DateTime(
    date.year,
    date.month,
    size == 2 ? 1 : date.day - (size == 0 ? 6 : 13),
  );
  ShiftBook period(DateTime date, int size) {
    final start = periodStart(date, size),
        end = DateTime(date.year, date.month, date.day + 1);
    return filter(
      (item) => !item.day.isBefore(start) && item.day.isBefore(end),
    );
  }

  List<double> get trend {
    int sum = 0;
    final total = income;
    return items.length < 2
        ? [0, total == 0 ? 0 : 1]
        : [
            for (final item in items.reversed)
              (sum += item.income) / (total > 0 ? total : 1),
          ];
  }
}

typedef PayPeriod = ({DateTime start, DateTime end, int size});
typedef PayReview = ({int cents, bool checked});

final class PayReviews extends ServiceData {
  PayReviews.sample()
    : _reviews = Map.unmodifiable({
        period(DateTime(2026, 6, 14), 1): (cents: 90000, checked: false),
      });

  PayReviews._(Map<PayPeriod, PayReview> values)
    : _reviews = Map.unmodifiable(values);

  final Map<PayPeriod, PayReview> _reviews;

  static PayPeriod period(DateTime date, int size) {
    final end = DateUtils.dateOnly(date);
    return (start: ShiftBook.periodStart(end, size), end: end, size: size);
  }

  PayReview? operator [](PayPeriod key) => _reviews[key];

  PayReviews enter(PayPeriod key, int cents) {
    if (cents < 0 || this[key]?.cents == cents) return this;
    return PayReviews._({..._reviews, key: (cents: cents, checked: false)});
  }

  PayReviews confirm(PayPeriod key, ShiftBook book) {
    final review = this[key];
    if (review == null ||
        review.checked ||
        !book.period(key.end, key.size).hasCompleteHours) {
      return this;
    }
    return PayReviews._({
      ..._reviews,
      key: (cents: review.cents, checked: true),
    });
  }

  PayReviews revise(Shift? previous, Shift next) {
    if (previous != null &&
        DateUtils.isSameDay(previous.day, next.day) &&
        previous.recordsHours == next.recordsHours &&
        previous.minutes == next.minutes &&
        previous.wage == next.wage) {
      return this;
    }
    bool covers(PayPeriod key, Shift? shift) {
      if (shift == null) return false;
      final day = DateUtils.dateOnly(shift.day);
      return !day.isBefore(key.start) && !day.isAfter(key.end);
    }

    return PayReviews._({
      for (final MapEntry(key: key, value: value) in _reviews.entries)
        key: value.checked && (covers(key, previous) || covers(key, next))
            ? (cents: value.cents, checked: false)
            : value,
    });
  }
}

final class HourlyComparison extends ServiceData {
  const HourlyComparison._(this.groups);

  factory HourlyComparison(ShiftBook book, String Function(Shift) group) {
    final entries = <String, List<Shift>>{};
    for (final shift in book.items) {
      final name = group(shift).trim();
      if (shift.minutes > 0 && name.isNotEmpty) {
        (entries[name] ??= <Shift>[]).add(shift);
      }
    }
    final groups = [
      for (final entry in entries.entries) (entry.key, ShiftBook(entry.value)),
    ]..sort((a, b) => b.$2.hourly.compareTo(a.$2.hourly));
    return HourlyComparison._(List.unmodifiable(groups));
  }

  final List<(String, ShiftBook)> groups;

  bool get tied =>
      groups.length >= 2 && groups.first.$2.hourly == groups[1].$2.hourly;

  int? get difference =>
      groups.length < 2 ? null : groups.first.$2.hourly - groups.last.$2.hourly;
}

final class TipEntry extends ServiceData {
  const TipEntry({this.field = const CardTips(), this.digits = ''});
  final TipField field;
  final String digits;
  TipEntry press(String key) {
    if (key == '⌫') {
      return TipEntry(
        field: field,
        digits: digits.isEmpty ? '' : digits.substring(0, digits.length - 1),
      );
    }
    final next = digits + key;
    return RegExp(r'^\d{0,6}(\.\d{0,2})?$').hasMatch(next)
        ? TipEntry(field: field, digits: next)
        : this;
  }

  int get cents {
    if (!RegExp(r'^\d{0,6}([.,]\d{0,2})?$').hasMatch(digits)) {
      throw FormatException('Invalid tip amount', digits);
    }
    final pieces = digits.replaceAll(',', '.').split('.');
    final fraction = pieces.length == 2 ? pieces.last.padRight(2, '0') : '00';
    return (int.tryParse(pieces.first) ?? 0) * 100 +
        (int.tryParse(fraction) ?? 0);
  }
}
