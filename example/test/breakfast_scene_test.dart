import 'package:base_design_system_example/journey/guided_setup_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/journey/breakfast_scene_widget.dart';
import 'package:base_design_system_example/journey/concept_widget.dart';
import 'package:base_design_system_example/journey/meal_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('scan frame follows the camera flow and disappears for review', (
    tester,
  ) async {
    for (final (compact, plain) in [
      (false, false),
      (true, false),
      (false, true),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConceptWidget(
              concept: const Camera(),
              child: SizedBox(
                width: 350,
                child: MealWidget(compact: compact, plain: plain),
              ),
            ),
          ),
        ),
      );
      final scene = find.byType(BreakfastSceneWidget);
      expect(tester.getSize(scene), Size(350, compact ? 174 : 315));
      expect(
        find.descendant(of: scene, matching: find.byType(CustomPaint)),
        findsNWidgets(plain ? 1 : 2),
      );
      expect(find.byType(MealLabelWidget), findsNWidgets(plain ? 0 : 2));
      if (!plain) {
        final scan = find.text(compact ? 'Analyze' : 'Analyze photo');
        final food = find.text(compact ? 'Fruit' : 'Pancakes');
        final bounds = tester.getRect(scene);
        expect(bounds.contains(tester.getCenter(scan)), isTrue);
        expect(bounds.contains(tester.getCenter(food)), isTrue);
        expect(tester.getCenter(scan).dy, lessThan(bounds.center.dy));
        expect(tester.getCenter(food).dy, greaterThan(bounds.center.dy));
      }
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ConceptWidget(
            concept: MacroSecret(),
            child: SizedBox(width: 300, child: MealWidget(compact: true)),
          ),
        ),
      ),
    );
    expect(find.byType(BreakfastSceneWidget), findsNothing);
  });

  testWidgets('large type wraps questions at their full heading size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: const SizedBox(
              width: 280,
              child: CompactQuestionWidget('Which goal should we start with?'),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<JourneyTextWidget>(find.byType(JourneyTextWidget)).size,
      32,
    );
    expect(tester.getSize(find.byType(Text)).height, greaterThan(54));
    expect(tester.takeException(), isNull);
  });
}
