import 'coral/coral_data.dart';
import 'coral/coral_flow_widget.dart';
import 'health/health_data.dart';
import 'health/health_flow_widget.dart';
import 'macros/macros_data.dart';
import 'macros/macros_flow_widget.dart';
import 'kitchen/kitchen_data.dart';
import 'kitchen/kitchen_flow_widget.dart';
import 'interval/interval_data.dart';
import 'interval/interval_flow_widget.dart';
import 'server_life/server_stage.dart';
import 'server_life/server_flow_widget.dart';
import 'strong/strong_stage.dart';
import 'strong/strong_flow_widget.dart';
import 'hevy/hevy_stage.dart';
import 'hevy/hevy_flow_widget.dart';
import 'gym/gym_stage.dart';
import 'gym/gym_flow_widget.dart';
import 'journey/concept_widget.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import 'nutrition_diary_widget.dart';
import 'showcase_widget.dart';
import 'showcase/showcase_route_index_widget.dart';

import 'journey/journey_widget.dart';

import 'journey/fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadJourneyFonts();
  const photographAsset = String.fromEnvironment('CAMERA_PHOTO');
  const root = String.fromEnvironment('KITCHEN_MEDIA');
  const flows = bool.fromEnvironment('FLOWS');
  const server = bool.fromEnvironment("SERVER_LIFE");
  const strong = bool.fromEnvironment("STRONG");
  const hevy = bool.fromEnvironment("HEVY");
  const gym = bool.fromEnvironment('GYM');
  const welcomeAsset = String.fromEnvironment('GYM_WELCOME');
  const planAsset = String.fromEnvironment('GYM_PLAN');
  AssetImage? suppliedPhoto(String path) =>
      path.isEmpty ? null : AssetImage(path);
  runApp(
    ExampleApplicationWidget(
      kitchenPhotos: root.isEmpty
          ? null
          : (dish) => AssetImage('$root/${dish.asset}.jpg'),
      showFlows: flows || gym || hevy || strong || server,
      serverStart: server && !flows ? const ServerWelcome() : null,
      serverPhotos: (
        google: suppliedPhoto(const String.fromEnvironment("SERVER_GOOGLE")),
        facebook: suppliedPhoto(
          const String.fromEnvironment("SERVER_FACEBOOK"),
        ),
      ),
      strongStart: strong && !flows ? const StrongWelcome() : null,
      strongPhotos: (
        deadlift: suppliedPhoto(
          const String.fromEnvironment("STRONG_DEADLIFT"),
        ),
        bench: suppliedPhoto(const String.fromEnvironment("STRONG_BENCH")),
        row: suppliedPhoto(const String.fromEnvironment("STRONG_ROW")),
        curl: suppliedPhoto(const String.fromEnvironment("STRONG_CURL")),
        squat: suppliedPhoto(const String.fromEnvironment("STRONG_SQUAT")),
        pull: suppliedPhoto(const String.fromEnvironment("STRONG_PULL")),
        pulldown: suppliedPhoto(
          const String.fromEnvironment("STRONG_PULLDOWN"),
        ),
        google: suppliedPhoto(const String.fromEnvironment("STRONG_GOOGLE")),
        facebook: suppliedPhoto(
          const String.fromEnvironment("STRONG_FACEBOOK"),
        ),
      ),
      hevyStart: hevy && !flows ? const HevyWelcome() : null,
      hevyPhotos: (
        providerIcon: suppliedPhoto(
          const String.fromEnvironment("HEVY_PROVIDER_ICON"),
        ),
        welcome: suppliedPhoto(const String.fromEnvironment("HEVY_WELCOME")),
        bench: suppliedPhoto(const String.fromEnvironment("HEVY_BENCH")),
        row: suppliedPhoto(const String.fromEnvironment("HEVY_ROW")),
        running: suppliedPhoto(const String.fromEnvironment("HEVY_RUNNING")),
        strength: suppliedPhoto(const String.fromEnvironment("HEVY_STRENGTH")),
        home: suppliedPhoto(const String.fromEnvironment("HEVY_HOME")),
        curl: suppliedPhoto(const String.fromEnvironment("HEVY_CURL")),
      ),
      gymStart: gym && !flows ? 0 : null,
      workoutPhotos: WorkoutPhotos(
        squat: suppliedPhoto(welcomeAsset),
        pullUp: suppliedPhoto(const String.fromEnvironment('GYM_PULL_UP')),
        bench: suppliedPhoto(planAsset),
        deadlift: suppliedPhoto(const String.fromEnvironment('GYM_DEADLIFT')),
        row: suppliedPhoto(const String.fromEnvironment('GYM_ROW')),
        curl: suppliedPhoto(const String.fromEnvironment('GYM_CURL')),
        pulldown: suppliedPhoto(const String.fromEnvironment('GYM_PULLDOWN')),
        home: suppliedPhoto(const String.fromEnvironment('GYM_HOME')),
        running: suppliedPhoto(const String.fromEnvironment('GYM_RUNNING')),
      ),
      gymPhotos: (
        welcome: welcomeAsset.isEmpty ? null : const AssetImage(welcomeAsset),
        plan: planAsset.isEmpty ? null : const AssetImage(planAsset),
      ),
      locale: const bool.fromEnvironment('PORTUGUESE')
          ? const Locale('pt')
          : null,
      cameraPhotograph: photographAsset.isEmpty
          ? null
          : const AssetImage(photographAsset),
      concept: switch (const String.fromEnvironment('CONCEPT')) {
        'fitness' => const Fitness(),
        'camera' => Camera(
          photograph: photographAsset.isEmpty
              ? null
              : const AssetImage(photographAsset),
        ),
        'menu' => const Menu(),
        _ => const MacroSecret(),
      },
      journey: flows || gym || hevy || strong || server
          ? null
          : const bool.fromEnvironment('PREMIUM')
          ? const Benefits()
          : const Welcome(),
      initialBrightness:
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
    ),
  );
}

final class ExampleApplicationWidget extends StatefulWidget {
  const ExampleApplicationWidget({
    super.key,
    this.initialBrightness = Brightness.light,
    this.showCatalog = false,
    this.journey,
    this.locale,
    this.concept = const MacroSecret(),
    this.showExamples = false,
    this.showFlows = false,
    this.coralStart,
    this.healthStart,
    this.macrosStart,
    this.kitchenStart,
    this.kitchenEdition = const KitchenRevision(),
    this.kitchenPhotos,
    this.intervalStart,
    this.intervalClock,
    this.serverStart,
    this.strongStart,
    this.strongClock,
    this.hevyStart,
    this.gymStart,
    this.serverPhotos,
    this.strongPhotos,
    this.hevyPhotos,
    this.gymPhotos,
    this.workoutPhotos = const WorkoutPhotos(),
    this.cameraPhotograph,
  });
  final Brightness initialBrightness;
  final bool showCatalog;
  final JourneyStep? journey;
  final Locale? locale;
  final Concept concept;
  final bool showExamples, showFlows;
  final KitchenEdition kitchenEdition;
  final CoralStage? coralStart;
  final HealthRoute? healthStart;
  final MacrosStage? macrosStart;
  final KitchenStage? kitchenStart;
  final KitchenPhotos? kitchenPhotos;
  final IntervalStage? intervalStart;
  final DateTime Function()? intervalClock;
  final ServerStage? serverStart;
  final StrongStage? strongStart;
  final DateTime Function()? strongClock;
  final HevyStage? hevyStart;
  final int? gymStart;
  final WorkoutPhotos workoutPhotos;
  final ServerPhotos? serverPhotos;
  final StrongPhotos? strongPhotos;
  final HevyPhotos? hevyPhotos;
  final GymPhotos? gymPhotos;
  final ImageProvider<Object>? cameraPhotograph;

  @override
  State<ExampleApplicationWidget> createState() =>
      _ExampleApplicationWidgetState();
}

final class _ExampleApplicationWidgetState
    extends State<ExampleApplicationWidget> {
  late CoralStage? coralStart = widget.coralStart;
  late CoralSession coralSession = CoralSession.seed();
  late HealthRoute? healthStart = widget.healthStart;
  late HealthSession healthSession = HealthSession.seed();
  late MacrosStage? macrosStart = widget.macrosStart;
  late KitchenStage? kitchenStart = widget.kitchenStart;
  late IntervalStage? intervalStart = widget.intervalStart;
  late ServerStage? serverStart = widget.serverStart;
  late StrongStage? strongStart = widget.strongStart;
  late HevyStage? hevyStart = widget.hevyStart;
  late int? gymStart = widget.gymStart;
  late Brightness _brightness = widget.initialBrightness;
  late JourneyStep? journey = widget.journey;
  late bool _showCatalog = widget.showCatalog;
  late bool _showExamples =
      widget.showExamples || widget.showFlows || widget.macrosStart != null;

  @override
  Widget build(BuildContext context) {
    final BaseThemeData theme = _brightness == Brightness.light
        ? const BaseLightThemeData(
            typography: BaseTypography(
              fontFamily: 'Inter',
              displayFamily: 'UberMove-Bold',
              textFamily: 'UberMoveText-Regular',
              labelFamily: 'UberMoveText-Medium',
              emphasisFamily: 'UberMoveText-Bold',
            ),
          )
        : const BaseDarkThemeData(
            typography: BaseTypography(
              fontFamily: 'Inter',
              displayFamily: 'UberMove-Bold',
              textFamily: 'UberMoveText-Regular',
              labelFamily: 'UberMoveText-Medium',
              emphasisFamily: 'UberMoveText-Bold',
            ),
          );
    return MaterialApp(
      locale: widget.locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('pt')],
      debugShowCheckedModeBanner: false,
      theme: theme.toMaterialTheme(),
      home: BaseAnimatedThemeWidget(
        data: theme,
        child: coralStart != null
            ? CoralFlowWidget(
                initial: coralStart!,
                session: coralSession,
                onChanged: (value) => setState(() => coralSession = value),
                onExit: () => setState(() {
                  coralStart = null;
                  _showExamples = true;
                }),
              )
            : healthStart != null
            ? HealthFlowWidget(
                initial: healthStart!,
                session: healthSession,
                photograph: widget.cameraPhotograph,
                onChanged: (value) => setState(() => healthSession = value),
                onExit: () => setState(() {
                  healthStart = null;
                  _showExamples = true;
                }),
              )
            : macrosStart != null
            ? MacrosFlowWidget(
                initial: macrosStart!,
                onExit: () => setState(() {
                  macrosStart = null;
                  _showExamples = true;
                }),
              )
            : kitchenStart != null
            ? KitchenFlowWidget(
                initial: kitchenStart!,
                edition: widget.kitchenEdition,
                photos: widget.kitchenPhotos,
                onExit: () => setState(() {
                  kitchenStart = null;
                  _showExamples = true;
                }),
              )
            : intervalStart != null
            ? IntervalFlowWidget(
                initial: intervalStart!,
                clock: widget.intervalClock,
                onExit: () => setState(() {
                  intervalStart = null;
                  _showExamples = true;
                }),
              )
            : serverStart != null
            ? ServerFlowWidget(
                initial: serverStart!,
                photos: widget.serverPhotos,
                onExit: () => setState(() {
                  serverStart = null;
                  _showExamples = true;
                }),
              )
            : strongStart != null
            ? StrongFlowWidget(
                initial: strongStart!,
                completionClock: widget.strongClock,
                photos: widget.strongPhotos,
                onExit: () => setState(() {
                  strongStart = null;
                  _showExamples = true;
                }),
              )
            : hevyStart != null
            ? HevyFlowWidget(
                initial: hevyStart!,
                photos: widget.hevyPhotos,
                onExit: () => setState(() {
                  hevyStart = null;
                  _showExamples = true;
                }),
              )
            : gymStart != null
            ? GymFlowWidget(
                initial: gymStart!,
                photos: widget.gymPhotos,
                workoutPhotos: widget.workoutPhotos,
                onExit: () => setState(() {
                  gymStart = null;
                  _showExamples = true;
                }),
              )
            : journey != null
            ? ConceptWidget(
                concept:
                    widget.concept is MacroSecret &&
                        widget.cameraPhotograph != null
                    ? MacroSecret(photograph: widget.cameraPhotograph)
                    : widget.concept,
                child: JourneyWidget(
                  start: journey!,
                  onExit: () => setState(() => journey = null),
                ),
              )
            : _showExamples
            ? ShowcaseRouteIndexWidget(
                kitchenPhotos: widget.kitchenPhotos,
                serverPhotos: widget.serverPhotos,
                strongPhotos: widget.strongPhotos,
                hevyPhotos: widget.hevyPhotos,
                startWithFlows:
                    widget.coralStart != null ||
                    widget.healthStart != null ||
                    widget.macrosStart != null ||
                    widget.kitchenStart != null ||
                    widget.intervalStart != null ||
                    widget.serverStart != null ||
                    widget.strongStart != null ||
                    widget.hevyStart != null ||
                    widget.showFlows ||
                    widget.gymStart != null,
                gymPhotos: widget.gymPhotos,
                workoutPhotos: widget.workoutPhotos,
                cameraPhotograph: widget.cameraPhotograph,
                onThemeChanged: _toggleTheme,
                onBack: () => setState(() {
                  _showExamples = false;
                  _showCatalog = true;
                }),
              )
            : _showCatalog
            ? ShowcaseWidget(
                onThemeChanged: _toggleTheme,
                onExamplesPressed: () => setState(() => _showExamples = true),
                onDiaryPressed: () => setState(() => _showCatalog = false),
              )
            : NutritionDiaryWidget(
                onCatalogPressed: () => setState(() => _showCatalog = true),
              ),
      ),
    );
  }

  void _toggleTheme() => setState(
    () => _brightness = _brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light,
  );
}
