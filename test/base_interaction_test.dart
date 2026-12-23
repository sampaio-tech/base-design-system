import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('search clear synchronizes controller and callback', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Chicken');
    addTearDown(controller.dispose);
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseSearchFieldWidget(
            controller: controller,
            hint: 'Search',
            clearLabel: 'Clear',
            onChanged: (value) => result = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(result, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented control reports typed value', (tester) async {
    int? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseSegmentedControlWidget(
            segments: const [
              BaseSegment(value: 1, label: 'Daily'),
              BaseSegment(value: 2, label: 'Weekly'),
            ],
            value: 1,
            onChanged: (value) => result = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Weekly'));
    expect(result, 2);
  });

  testWidgets('numeric stepper respects upper and lower bounds', (
    tester,
  ) async {
    int? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseStepperWidget(
            value: 9,
            min: 0,
            max: 10,
            step: 3,
            onChanged: (value) => result = value,
            decreaseLabel: 'Decrease',
            increaseLabel: 'Increase',
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Increase'));
    expect(result, 10);
    await tester.tap(find.bySemanticsLabel('Decrease'));
    expect(result, 6);
  });

  testWidgets('bottom navigation reports selected destination', (tester) async {
    String? destination;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BaseBottomNavigationWidget(
            destinations: const [
              BaseNavigationDestination(
                value: 'home',
                label: 'Home',
                icon: Icons.home_outlined,
              ),
              BaseNavigationDestination(
                value: 'profile',
                label: 'Profile',
                icon: Icons.person_outline,
              ),
            ],
            value: 'home',
            onChanged: (value) => destination = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Profile'));
    expect(destination, 'profile');
    expect(tester.takeException(), isNull);
  });

  testWidgets('ring progress clamps out of range values', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BaseRingProgressWidget(
            value: 2,
            semanticLabel: 'Goal completion',
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      1,
    );
  });
}
