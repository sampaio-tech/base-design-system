import 'dart:math' as math;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../macros/illustration.dart';
import '../macros/macros_data.dart'
    show Breakfast, Entry, Food, Journal, Meal, Nutrition;
import '../showcase/gallery_directory.dart' show normalizeGalleryQuery;
import 'health_data.dart';
import 'health_week.dart';
import 'health_samples.dart';

part 'health_energy_widget.dart';
part 'health_heart_widget.dart';
part 'health_voice_widget.dart';

part 'health_training_widget.dart';
part 'health_achievements_widget.dart';
part 'health_sports_art_widget.dart';
part 'health_report_widget.dart';
part 'health_chart_widget.dart';

part 'health_favorites_widget.dart';
part 'health_manual_widget.dart';
part 'health_photo_widget.dart';
part 'health_description_widget.dart';
part 'health_review_widget.dart';

part 'health_controls_widget.dart';
part 'health_home_widget.dart';
part 'health_intake_widget.dart';
part 'health_sheet_widget.dart';

final class HealthGroupWidget extends StatelessWidget {
  const HealthGroupWidget({
    super.key,
    required this.presentation,
    required this.open,
  });
  final HealthPresentation presentation;
  final ValueChanged<HealthRoute> open;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseSectionHeaderWidget(title: presentation.name),
        for (final (index, stage) in HealthStage.order.indexed)
          BaseListItemWidget(
            key: ValueKey('${presentation.prefix}/screen/$index'),
            title: copy(stage.english, stage.portuguese),
            trailing: const BaseIconWidget(BaseIconData.following),
            onPressed: () => open((presentation: presentation, stage: stage)),
          ),
      ],
    );
  }
}

final class HealthFlowWidget extends StatefulWidget {
  const HealthFlowWidget({
    super.key,
    required this.initial,
    this.photograph,
    required this.session,
    required this.onChanged,
    required this.onExit,
  });
  final HealthRoute initial;
  final ImageProvider<Object>? photograph;
  final HealthSession session;
  final ValueChanged<HealthSession> onChanged;
  final VoidCallback onExit;
  @override
  State<HealthFlowWidget> createState() => _HealthFlowWidgetState();
}

final class _HealthFlowWidgetState extends State<HealthFlowWidget> {
  late bool daily = widget.initial.stage is HealthIntake;
  HealthReport? report;
  bool energy = false;
  bool heart = false;
  List<ActivityStage> activities = const [];

  void openActivity(ActivityStage stage) {
    if (activities.isNotEmpty && activities.last == stage) return;
    FocusScope.of(context).unfocus();
    setState(() => activities = [...activities, stage]);
  }

  void updateActivity(ActivityHistory history) {
    widget.onChanged(widget.session.withActivity(history));
  }

  Future<void> confirmWorkout(HealthWorkout workout) async {
    if (busy) return;
    busy = true;
    final history = widget.session.activity;
    final result = await present<bool>(
      HealthWorkoutSheetWidget(workout: workout, history: history),
      380,
    );
    busy = false;
    if (!mounted || result != true || history != widget.session.activity) {
      return;
    }
    updateActivity(history.confirm(workout));
    if (activities.length > 1 &&
        activities[activities.length - 2] is HealthChallenge) {
      back();
    } else {
      openActivity(const HealthChallenge());
    }
  }

  bool busy = false;
  bool browsing = false;
  bool editing = false;
  bool reviewing = false;
  bool starred = false;
  bool modifying = false;
  Meal selectedMeal = const Breakfast();
  HealthProduct? product;
  Entry? pending;
  HealthDraft? description;
  bool camera = false;
  bool analysis = false;

  void browse(Meal meal) {
    setState(() {
      selectedMeal = meal;
      browsing = true;
    });
  }

  void begin(HealthProduct? value, bool modify) {
    setState(() {
      product = value;
      modifying = modify;
      starred =
          description == null &&
          (value == null || widget.session.favorites.contains(value));
      editing = true;
      pending = null;
    });
  }

  void preview(Entry entry) {
    if (!editing || reviewing) return;
    setState(() {
      pending = entry;
      reviewing = true;
    });
  }

  void discard() {
    FocusScope.of(context).unfocus();
    setState(() {
      reviewing = false;
      editing = false;
      browsing = false;
      camera = false;
      analysis = false;
      description = null;
      product = null;
      pending = null;
    });
  }

  void commit() {
    final entry = pending;
    if (!reviewing || entry == null || entry.day != widget.session.day) return;
    final result = widget.session.record(entry, product, starred);
    discard();
    setState(() => daily = true);
    widget.onChanged(result);
  }

  bool get vivid => widget.initial.presentation is HealthIcons;
  HealthCopy get copy => HealthCopy.of(context);

  @override
  void initState() {
    super.initState();
    final start = widget.initial.stage;
    camera = start is HealthCamera || start is HealthAnalysis;
    analysis = start is HealthAnalysis;
    energy = start is HealthEnergy;
    heart = start is HealthHeart;
    if (start is HealthVoice) {
      daily = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || busy) return;
        busy = true;
        final write = await present<bool>(HealthVoiceWidget(vivid: vivid), 467);
        busy = false;
        if (mounted && write == true) await describeMeal(null, true);
      });
    }
    if (start is HealthTextEntry) {
      daily = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) describeMeal();
      });
    }
    if (start is ActivityStage) activities = [start];
    if (start is HealthReport) {
      daily = true;
      report = start;
    }
    browsing = start is HealthFavorites;
    editing = start is HealthManual || start is HealthReview;
    reviewing = start is HealthReview;
    if (reviewing) {
      product = example;
      starred = widget.session.favorites.any(
        (item) => item.food == product!.food,
      );
      final food = product!.food!;
      pending = Entry(widget.session.day, selectedMeal, food, food.quantity);
    } else if (editing) {
      product = HealthProduct.manual;
    }
    if (widget.initial.stage is HealthActions) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) quick();
      });
    }
  }

  void back() {
    if (activities.isNotEmpty) {
      setState(() => activities = activities.sublist(0, activities.length - 1));
    } else if (heart) {
      setState(() => heart = false);
    } else if (energy) {
      setState(() => energy = false);
    } else if (report != null) {
      setState(
        () => report = report is WeeklyOverview ? null : const WeeklyOverview(),
      );
    } else if (reviewing) {
      setState(() => reviewing = false);
    } else if (editing) {
      final draft = description;
      setState(() {
        editing = false;
        description = null;
        pending = null;
        product = null;
      });
      if (draft != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) describeMeal(draft);
        });
      }
    } else if (analysis) {
      setState(() => analysis = false);
    } else if (camera) {
      setState(() => camera = false);
    } else if (browsing) {
      setState(() => browsing = false);
    } else if (daily) {
      setState(() => daily = false);
    } else {
      widget.onExit();
    }
  }

  Future<T?> present<T>(Widget child, double height) =>
      BaseAdaptiveSheetWidget.show<T>(
        context,
        preferredHeight: height,
        usePrimarySurface: true,
        padding: const EdgeInsets.fromLTRB(18, 32, 18, 12),
        child: BaseThemeWidget(data: BaseThemeWidget.of(context), child: child),
      );

  Future<void> details(String title) async {
    if (busy) return;
    busy = true;
    await present<void>(HealthNoticeWidget(title: title), 246);
    busy = false;
  }

  Future<void> chooseDay() async {
    if (busy) return;
    busy = true;
    final value = await present<DateTime>(
      HealthDateWidget(day: widget.session.day),
      458,
    );
    busy = false;
    if (mounted && value != null) {
      widget.onChanged(widget.session.select(value));
    }
  }

  Future<void> quick() async {
    if (busy) return;
    busy = true;
    final choice = await present<LoggingMethod>(
      HealthActionsWidget(vivid: vivid),
      372,
    );
    busy = false;
    if (!mounted || choice == null) return;
    if (choice is VoiceMethod) {
      await describeMeal();
    } else if (choice is FavoritesMethod) {
      await edit(const Breakfast(), adding: true);
    } else {
      setState(() {
        camera = true;
        selectedMeal = const Breakfast();
      });
    }
  }

  Future<void> describeMeal([
    HealthDraft? previous,
    bool focusOnOpen = false,
  ]) async {
    if (busy || editing) return;
    busy = true;
    final day = widget.session.day;
    final draft = await present<HealthDraft>(
      HealthDescriptionWidget(
        focusOnOpen: focusOnOpen,
        day: day,
        initial: previous?.description ?? '',
        vivid: vivid,
      ),
      410,
    );
    busy = false;
    if (!mounted || draft == null || draft.day != widget.session.day) return;
    description = draft;
    selectedMeal = const Breakfast();
    begin(null, false);
  }

  HealthProduct get example => widget.session.favorites.firstWhere(
    (value) => value.food == HealthProduct.pancakes.food,
    orElse: () => HealthProduct.pancakes,
  );

  Future<void> edit(Meal meal, {bool adding = false}) async {
    if (busy) return;
    busy = true;
    final original = widget.session;
    final result = await present<Journal>(
      HealthEditorWidget(
        session: original,
        initial: meal,
        adding: adding,
        onBrowse: browse,
      ),
      adding ? 538 : 508,
    );
    busy = false;
    if (mounted && result != null) widget.onChanged(original.save(result));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final reviewEntry = pending;
    final date = session.day == HealthSession.today
        ? copy.today
        : MaterialLocalizations.of(context).formatMediumDate(session.day);
    return BaseFlowWidget<HealthStage>(
      steps: [
        const HealthHome(),
        if (energy) const HealthEnergy(),
        if (heart) const HealthHeart(),
        ...activities,
        if (daily) const HealthIntake(),
        if (report != null) const WeeklyOverview(),
        if (report != null && report is! WeeklyOverview) report!,
        if (camera) const HealthCamera(),
        if (analysis) const HealthAnalysis(),
        if (browsing) const HealthFavorites(),
        if (editing) const HealthManual(),
        if (reviewing) const HealthReview(),
      ],
      onBack: back,
      builder: (context, step) => switch (step) {
        HealthEnergy() || HealthHeart() => HealthSamplePageWidget(
          heart: step is HealthHeart,
          day: session.day,
          vivid: vivid,
          onBack: back,
          onCalendar: chooseDay,
          onDetails: details,
          onHeart: () => setState(() => heart = true),
          onLibrary: () => openActivity(const HealthLibrary()),
        ),
        HealthCamera() => HealthCameraWidget(
          photograph: widget.photograph,
          vivid: vivid,
          onBack: back,
          onCancel: discard,
          onText: describeMeal,
          onExample: () => setState(() => analysis = true),
        ),
        HealthAnalysis() => HealthAnalysisWidget(
          photograph: widget.photograph,
          vivid: vivid,
          date: date,
          meal: selectedMeal,
          onBack: back,
          onCancel: discard,
          onContinue: () => begin(example, false),
        ),
        HealthLibrary() => HealthLibraryWidget(
          vivid: vivid,
          onBack: back,
          onChoose: confirmWorkout,
        ),
        HealthMedals() => HealthMedalsWidget(
          history: session.activity,
          vivid: vivid,
          onBack: back,
          onChallenge: () => openActivity(const HealthChallenge()),
          onChanged: updateActivity,
        ),
        HealthChallenge() => HealthChallengeWidget(
          history: session.activity,
          vivid: vivid,
          onBack: back,
          onLibrary: () => openActivity(const HealthLibrary()),
          onChanged: updateActivity,
        ),
        HealthReport() => HealthReportWidget(
          stage: step,
          week: HealthWeek.from(session.journal, session.day),
          vivid: vivid,
          onSelect: (day) => widget.onChanged(session.select(day)),
          onCalendar: chooseDay,
          onBack: back,
          onOpen: (value) => setState(() => report = value),
          onDiary: () => setState(() => report = null),
        ),
        HealthFavorites() => HealthFavoritesWidget(
          date: date,
          meal: selectedMeal,
          vivid: vivid,
          favorites: session.favorites,
          onBack: back,
          onChoose: begin,
        ),
        HealthManual() => HealthManualWidget(
          description: description?.description.trim(),
          day: description?.day ?? session.day,
          date: date,
          meal: selectedMeal,
          product: product,
          modifying: modifying,
          vivid: vivid,
          onBack: back,
          onCancel: discard,
          onReview: preview,
        ),
        HealthReview() => HealthReviewWidget(
          entry: reviewEntry!,
          date: date,
          vivid: vivid,
          starred: starred,
          current: session.total,
          onEdit: back,
          onSave: commit,
          photograph: widget.photograph,
          onStar: () => setState(() => starred = !starred),
        ),
        HealthIntake() => HealthIntakeWidget(
          vivid: vivid,
          session: session,
          date: date,
          onDay: chooseDay,
          onBack: back,
          onAdd: quick,
          onMeal: edit,
          onReport: () => setState(() => report = const WeeklyOverview()),
        ),
        _ => HealthHomeWidget(
          onActivity: openActivity,
          onEnergy: () => setState(() => energy = true),
          vivid: vivid,
          session: session,
          date: date,
          onDay: chooseDay,
          onAdd: quick,
          onDetails: details,
          onOpen: () => setState(() => daily = true),
        ),
      },
    );
  }
}
