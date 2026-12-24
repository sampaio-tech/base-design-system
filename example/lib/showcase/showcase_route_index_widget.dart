import '../coral/coral_data.dart';
import '../coral/coral_flow_widget.dart';
import '../health/health_data.dart';
import '../health/health_flow_widget.dart';
import '../macros/macros_data.dart';
import '../macros/macros_flow_widget.dart';
import 'gallery_directory.dart';
import 'gallery_search_widget.dart';
import '../kitchen/kitchen_data.dart';
import '../kitchen/kitchen_flow_widget.dart';
import '../interval/interval_data.dart';
import '../interval/interval_flow_widget.dart';
import '../server_life/server_stage.dart';
import '../server_life/server_flow_widget.dart';
import '../strong/strong_stage.dart';
import '../strong/strong_flow_widget.dart';
import '../hevy/hevy_stage.dart';
import '../hevy/hevy_flow_widget.dart';
import '../hevy/hevy_intro_widget.dart';
import '../gym/gym_stage.dart';
import '../gym/gym_flow_widget.dart';
import '../gym/gym_group_widget.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import '../journey/concept_widget.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart';
import 'journey_group_widget.dart';
import 'demo_flow_widget.dart';
import 'showcase_registry.dart';

final class ShowcaseRouteIndexWidget extends StatefulWidget {
  const ShowcaseRouteIndexWidget({
    super.key,
    this.onBack,
    this.startWithFlows = false,
    this.kitchenPhotos,
    this.serverPhotos,
    this.strongPhotos,
    this.hevyPhotos,
    this.gymPhotos,
    this.workoutPhotos = const WorkoutPhotos(),
    this.onThemeChanged,
    this.cameraPhotograph,
  });
  final bool startWithFlows;
  final WorkoutPhotos workoutPhotos;
  final KitchenPhotos? kitchenPhotos;
  final ServerPhotos? serverPhotos;
  final StrongPhotos? strongPhotos;
  final HevyPhotos? hevyPhotos;
  final GymPhotos? gymPhotos;
  final ImageProvider<Object>? cameraPhotograph;
  final VoidCallback? onThemeChanged;
  final VoidCallback? onBack;
  @override
  State<ShowcaseRouteIndexWidget> createState() =>
      _ShowcaseRouteIndexWidgetState();
}

final class _ShowcaseRouteIndexWidgetState
    extends State<ShowcaseRouteIndexWidget> {
  late bool flows = widget.startWithFlows;

  KitchenEdition edition = const KitchenRevision();
  CoralStage? coralStart;
  CoralSession coralSession = CoralSession.seed();
  void openCoral(CoralStage stage) => setState(() => coralStart = stage);
  HealthRoute? healthStart;
  HealthSession healthSession = HealthSession.seed();
  void openHealth(HealthRoute route) => setState(() => healthStart = route);
  MacrosStage? macrosStart;
  void openMacros(MacrosStage stage) => setState(() => macrosStart = stage);
  KitchenStage? kitchenStart;
  IntervalStage? intervalStart;
  ServerStage? serverStart;
  StrongStage? strongStart;
  HevyStage? hevyStart;
  int? gymStart;
  int revision = 0;
  List<Concept> get concepts => [
    MacroSecret(photograph: widget.cameraPhotograph),
    const Fitness(),
    Camera(photograph: widget.cameraPhotograph),
    const Menu(),
  ];
  void openGym(int value) => setState(() => gymStart = value);
  void openHevy(HevyStage value) => setState(() => hevyStart = value);
  void openStrong(StrongStage value) => setState(() => strongStart = value);
  void openServer(ServerStage value) => setState(() => serverStart = value);
  void openInterval(IntervalStage value) =>
      setState(() => intervalStart = value);
  void openKitchen(KitchenEdition version, KitchenStage value) => setState(() {
    edition = version;
    kitchenStart = value;
  });
  Future<void> search() async {
    final result = await BaseFlowWidget.push<GalleryDestination>(
      context,
      child: BaseThemeWidget(
        data: BaseThemeWidget.of(context),
        child: GallerySearchWidget(
          families: galleryFamilies(
            concepts: concepts,
            journey: open,
            gym: openGym,
            hevy: openHevy,
            strong: openStrong,
            server: openServer,
            interval: openInterval,
            coral: openCoral,
            health: openHealth,
            macros: openMacros,
            kitchen: openKitchen,
          ),
        ),
      ),
    );
    if (mounted) result?.open();
  }

  void close() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      coralStart = null;
      healthStart = null;
      macrosStart = null;
      kitchenStart = null;
      intervalStart = null;
      serverStart = null;
      strongStart = null;
      hevyStart = null;
      gymStart = null;
    });
  }

  void open(Concept concept, JourneyStep step) {
    BaseFlowWidget.push<void>(
      context,
      child: JourneyHostWidget(
        concept: concept,
        start: step,
        onThemeChanged: widget.onThemeChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final copy = JourneyCopy.of(context);
    final onBack = widget.onBack;
    final coral = coralStart;
    if (coral != null) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: CoralFlowWidget(
          key: ValueKey(revision),
          initial: coral,
          session: coralSession,
          onChanged: (value) => setState(() => coralSession = value),
          onExit: close,
        ),
        bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : GalleryControlsWidget(
                onExit: close,
                onThemeChanged: widget.onThemeChanged,
                onReset: () => setState(() {
                  coralSession = CoralSession.seed();
                  revision++;
                }),
              ),
      );
    }
    final route = healthStart;
    if (route != null) {
      return Scaffold(
        body: HealthFlowWidget(
          key: ValueKey(revision),
          initial: route,
          session: healthSession,
          photograph: widget.cameraPhotograph,
          onChanged: (value) => setState(() => healthSession = value),
          onExit: close,
        ),
        bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : GalleryControlsWidget(
                onExit: close,
                onThemeChanged: widget.onThemeChanged,
                onPresentation: () => setState(() {
                  healthStart = (
                    stage: route.stage,
                    presentation: route.presentation is HealthIcons
                        ? const HealthStandard()
                        : const HealthIcons(),
                  );
                }),
                onReset: () => setState(() {
                  healthSession = HealthSession.seed();
                  revision++;
                }),
              ),
      );
    }
    if (macrosStart != null ||
        kitchenStart != null ||
        intervalStart != null ||
        serverStart != null ||
        strongStart != null ||
        gymStart != null ||
        hevyStart != null) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: macrosStart != null
            ? MacrosFlowWidget(
                key: ValueKey(revision),
                initial: macrosStart!,
                onExit: close,
              )
            : kitchenStart != null
            ? KitchenFlowWidget(
                key: ValueKey(revision),
                initial: kitchenStart!,
                edition: edition,
                photos: widget.kitchenPhotos,
                onExit: close,
              )
            : intervalStart != null
            ? IntervalFlowWidget(
                key: ValueKey(revision),
                initial: intervalStart!,
                onExit: close,
              )
            : serverStart != null
            ? ServerFlowWidget(
                key: ValueKey(revision),
                initial: serverStart!,
                photos: widget.serverPhotos,
                onExit: close,
              )
            : strongStart != null
            ? StrongFlowWidget(
                key: ValueKey(revision),
                initial: strongStart!,
                photos: widget.strongPhotos,
                onExit: close,
              )
            : hevyStart != null
            ? HevyFlowWidget(
                key: ValueKey(revision),
                initial: hevyStart!,
                photos: widget.hevyPhotos,
                onExit: close,
              )
            : GymFlowWidget(
                key: ValueKey(revision),
                initial: gymStart!,
                photos: widget.gymPhotos,
                workoutPhotos: widget.workoutPhotos,
                onExit: close,
              ),
        bottomNavigationBar:
            macrosStart != null && MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : GalleryControlsWidget(
                onExit: close,
                onThemeChanged: widget.onThemeChanged,
                onReset: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => revision++);
                },
              ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseNavigationHeaderWidget(
                title: flows ? copy.flowIndex : 'Screen examples',
                leading: onBack == null
                    ? null
                    : BaseButtonWidget.assetIcon(
                        icon: BaseIconData.back,
                        semanticLabel: 'Back to components',
                        kind: const BaseTertiaryButtonKind(),
                        onPressed: onBack,
                      ),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.grid_view),
                    onPressed: () => setState(() => flows = !flows),
                    label: Text(flows ? copy.otherExamples : copy.flowIndex),
                  ),
                  if (flows && widget.onThemeChanged != null)
                    IconButton(
                      tooltip: copy.switchTheme,
                      icon: const Icon(Icons.brightness_6),
                      onPressed: widget.onThemeChanged,
                    ),
                ],
              ),
              if (flows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BasePressButtonWidget(
                    key: const ValueKey('gallery/search'),
                    onPressed: search,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colors.backgroundSecondary,
                      foregroundColor: theme.colors.contentPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search),
                        const SizedBox(width: 10),
                        Expanded(child: Text(copy.findScreen)),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: ListView(
                  key: PageStorageKey(flows),
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    if (flows) ...[
                      for (final concept in concepts)
                        JourneyGroupWidget(concept: concept, onOpen: open),
                      GymGroupWidget(onOpen: openGym),
                      HevyGroupWidget(onOpen: openHevy),
                      StrongGroupWidget(onOpen: openStrong),
                      ServerGroupWidget(onOpen: openServer),
                      for (final watch in [false, true])
                        IntervalGroupWidget(watch: watch, onOpen: openInterval),
                      MacrosGroupWidget(open: openMacros),
                      for (final version in KitchenEdition.values)
                        KitchenGroupWidget(
                          edition: version,
                          onOpen: (value) => openKitchen(version, value),
                        ),
                      for (final presentation in HealthPresentation.order)
                        HealthGroupWidget(
                          presentation: presentation,
                          open: openHealth,
                        ),
                      CoralGroupWidget(open: openCoral),
                    ] else ...[
                      const SizedBox(height: 12),
                      BaseTextWidget(
                        '${ShowcaseRegistry.routes.length} interactive examples',
                        tone: BaseTextTone.secondary,
                      ),
                      const SizedBox(height: 24),
                      for (final flow in ShowcaseRegistry.flows) ...[
                        BaseSectionHeaderWidget(title: flow.title),
                        const SizedBox(height: 8),
                        for (final route in ShowcaseRegistry.routes.where(
                          (route) => route.flow == flow,
                        ))
                          BaseListItemWidget(
                            key: ValueKey(route.id),
                            title: route.step.title,
                            subtitle:
                                'Step ${route.index + 1} of ${flow.steps.length}',
                            trailing: const BaseIconWidget(
                              BaseIconData.following,
                            ),
                            showDivider: true,
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (context) => BaseThemeWidget(
                                  data: theme,
                                  child: DemoFlowWidget(route: route),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class GalleryControlsWidget extends StatelessWidget {
  const GalleryControlsWidget({
    super.key,
    required this.onExit,
    required this.onReset,
    this.onPresentation,
    required this.onThemeChanged,
  });
  final VoidCallback onExit, onReset;
  final VoidCallback? onPresentation;
  final VoidCallback? onThemeChanged;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            tooltip: copy.flowIndex,
            icon: const Icon(Icons.grid_view),
            onPressed: onExit,
          ),
          IconButton(
            tooltip: copy.resetScreen,
            icon: const Icon(Icons.refresh),
            onPressed: onReset,
          ),
          if (onPresentation != null)
            IconButton(
              key: const ValueKey('health/presentation'),
              tooltip: HealthCopy.of(context)('Switch icons', 'Trocar ícones'),
              icon: const BaseIconWidget(BaseIconData.visibility),
              onPressed: onPresentation,
            ),
          if (onThemeChanged != null)
            IconButton(
              tooltip: copy.switchTheme,
              icon: const Icon(Icons.brightness_6),
              onPressed: onThemeChanged,
            ),
        ],
      ),
    );
  }
}

final class JourneyHostWidget extends StatefulWidget {
  const JourneyHostWidget({
    super.key,
    required this.concept,
    required this.start,
    required this.onThemeChanged,
  });
  final Concept concept;
  final JourneyStep start;
  final VoidCallback? onThemeChanged;
  @override
  State<JourneyHostWidget> createState() => _JourneyHostWidgetState();
}

final class _JourneyHostWidgetState extends State<JourneyHostWidget> {
  int revision = 0;
  void exit() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: ConceptWidget(
      concept: widget.concept,
      child: JourneyWidget(
        key: ValueKey(revision),
        start: widget.start,
        onExit: exit,
        returnToIndex: true,
      ),
    ),
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : GalleryControlsWidget(
            onExit: exit,
            onThemeChanged: widget.onThemeChanged,
            onReset: () {
              FocusScope.of(context).unfocus();
              setState(() => revision++);
            },
          ),
  );
}
