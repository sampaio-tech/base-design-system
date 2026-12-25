import '../coral/coral_data.dart';
import '../health/health_data.dart';
import '../macros/macros_data.dart';
import 'package:flutter/foundation.dart';
import '../journey/concept_widget.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_copy.dart';
import '../gym/gym_stage.dart';
import '../gym/report_copy.dart';
import '../hevy/hevy_copy.dart';
import '../hevy/hevy_stage.dart';
import '../strong/strong_copy.dart';
import '../strong/strong_stage.dart';
import '../server_life/server_copy.dart';
import '../server_life/server_stage.dart';
import '../interval/interval_copy.dart';
import '../interval/interval_data.dart';
import '../kitchen/kitchen_copy.dart';
import '../kitchen/kitchen_data.dart';
import 'journey_group_widget.dart';

String normalizeGalleryQuery(String value) {
  const accented = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const plain = 'aaaaaeeeeiiiiooooouuuuc';
  final text = value.toLowerCase().replaceAll(RegExp(r'[\u0300-\u036f]'), '');
  final buffer = StringBuffer();
  for (final letter in text.split('')) {
    final index = accented.indexOf(letter);
    buffer.write(index < 0 ? letter : plain[index]);
  }
  return buffer.toString().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();
}

typedef GalleryFamily = ({
  String name,
  bool watchPreview,
  Set<String> searchTerms,
  List<GalleryDestination> screens,
});
typedef GalleryDestination = ({
  String family,
  int number,
  String english,
  String portuguese,
  String keywords,
  VoidCallback open,
});

List<GalleryDestination> galleryMatches(
  List<GalleryFamily> families,
  String query,
) {
  final words = normalizeGalleryQuery(query).split(' ');
  final number = int.tryParse(words.last, radix: 10);
  final qualifier = words.take(words.length - 1);
  final numbered =
      number != null &&
      families.any((family) => qualifier.every(family.searchTerms.contains));
  final matches = <GalleryDestination>[];
  final coral = <GalleryDestination>[];
  final samples = <GalleryDestination>[];
  final descriptions = <GalleryDestination>[];
  final activities = <GalleryDestination>[];
  final reports = <GalleryDestination>[];
  final registration = <GalleryDestination>[];
  for (final family in families) {
    if (numbered && !qualifier.every(family.searchTerms.contains)) continue;
    final health = HealthPresentation.order.any(
      (value) => value.name == family.name,
    );
    for (final screen in family.screens) {
      if (numbered) {
        if (screen.number != number) continue;
      } else if (!words.every(screen.keywords.contains)) {
        continue;
      }
      if (family.name == CoralStage.family) {
        coral.add(screen);
      } else if (health && screen.number > 15) {
        samples.add(screen);
      } else if (health && screen.number > 12) {
        descriptions.add(screen);
      } else if (health && screen.number > 9) {
        activities.add(screen);
      } else if (health && screen.number > 6) {
        reports.add(screen);
      } else if (health && screen.number > 3) {
        registration.add(screen);
      } else {
        matches.add(screen);
      }
    }
  }
  return List.unmodifiable([
    ...matches,
    ...registration,
    ...reports,
    ...activities,
    ...descriptions,
    ...samples,
    ...coral,
  ]);
}

GalleryFamily galleryFamily<T>(
  String name,
  List<T> stages,
  List<String> english,
  List<String> portuguese,
  ValueChanged<T> open, {
  String aliases = '',
  bool watchPreview = false,
}) {
  assert(english.length == stages.length && portuguese.length == stages.length);
  return (
    name: name,
    watchPreview: watchPreview,
    searchTerms: Set<String>.unmodifiable(
      normalizeGalleryQuery('$name $aliases').split(' '),
    ),
    screens: List<GalleryDestination>.unmodifiable([
      for (final (index, stage) in stages.indexed)
        (
          family: name,
          number: index + 1,
          english: english[index].replaceAll('\n', ' '),
          portuguese: portuguese[index].replaceAll('\n', ' '),
          keywords: normalizeGalleryQuery(
            '$name $aliases ${index + 1} ${english[index]} ${portuguese[index]}',
          ),
          open: () => open(stage),
        ),
    ]),
  );
}

List<GalleryFamily> galleryFamilies({
  required List<Concept> concepts,
  required void Function(Concept, JourneyStep) journey,
  required ValueChanged<CoralStage> coral,
  required ValueChanged<HealthRoute> health,
  required ValueChanged<MacrosStage> macros,
  required ValueChanged<int> gym,
  required ValueChanged<HevyStage> hevy,
  required ValueChanged<StrongStage> strong,
  required ValueChanged<ServerStage> server,
  required ValueChanged<IntervalStage> interval,
  required void Function(KitchenEdition, KitchenStage) kitchen,
}) {
  const englishTimer = EnglishIntervalCopy(),
      portugueseTimer = PortugueseIntervalCopy();
  return List.unmodifiable([
    for (final concept in concepts)
      galleryFamily(
        concept.title,
        JourneyGroupWidget.steps,
        JourneyGroupWidget.titles(concept, const EnglishCopy()),
        JourneyGroupWidget.titles(concept, const PortugueseCopy()),
        (step) => journey(concept, step),
      ),
    galleryFamily(
      'Gym WP',
      GymStage.order,
      [
        for (final (i, label) in const EnglishGymCopy().entries.indexed)
          GymStage.order[i] is GymWorkoutSummary
              ? const EnglishReportCopy().workoutSummary
              : label,
      ],
      [
        for (final (i, label) in const PortugueseGymCopy().entries.indexed)
          GymStage.order[i] is GymWorkoutSummary
              ? const PortugueseReportCopy().workoutSummary
              : label,
      ],
      (stage) => gym(stage.position),
    ),
    galleryFamily(
      'Hevy',
      HevyStage.order,
      const EnglishHevyCopy().entries,
      const PortugueseHevyCopy().entries,
      hevy,
    ),
    galleryFamily(
      'Strong',
      StrongStage.order,
      const EnglishStrongCopy().entries,
      const PortugueseStrongCopy().entries,
      strong,
    ),
    galleryFamily(
      'ServerLife',
      ServerStage.order,
      const EnglishServerCopy().entries,
      const PortugueseServerCopy().entries,
      server,
    ),
    for (final watch in [false, true])
      galleryFamily(
        watch ? 'Interval Timer · Watch' : 'Interval Timer',
        IntervalStage.order.where((stage) => stage.watch == watch).toList(),
        [
          for (final stage in IntervalStage.order)
            if (stage.watch == watch) englishTimer.entries[stage.index],
        ],
        [
          for (final stage in IntervalStage.order)
            if (stage.watch == watch) portugueseTimer.entries[stage.index],
        ],
        interval,
        watchPreview: watch,
        aliases: watch
            ? '${englishTimer.preview} ${portugueseTimer.preview}'
            : 'iPhone',
      ),
    galleryFamily(
      'Macros',
      MacrosStage.order,
      [for (final stage in MacrosStage.order) stage.english],
      [for (final stage in MacrosStage.order) stage.portuguese],
      macros,
    ),
    for (final edition in KitchenEdition.values)
      galleryFamily(
        edition is KitchenOriginal ? 'ReciMe · Original' : edition.label,
        KitchenStage.order,
        const EnglishKitchenCopy().entries,
        const PortugueseKitchenCopy().entries,
        (stage) => kitchen(edition, stage),
      ),
    for (final presentation in HealthPresentation.order)
      galleryFamily(
        presentation.name,
        HealthStage.order,
        [for (final stage in HealthStage.order) stage.english],
        [for (final stage in HealthStage.order) stage.portuguese],
        (stage) => health((presentation: presentation, stage: stage)),
        aliases: presentation is HealthIcons
            ? 'health icons ícones'
            : 'health standard padrão',
      ),
    galleryFamily(
      CoralStage.family,
      CoralStage.order,
      [for (final stage in CoralStage.order) stage.english],
      [for (final stage in CoralStage.order) stage.portuguese],
      coral,
    ),
  ]);
}
