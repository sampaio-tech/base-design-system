import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('semantic foreground contrast is adequate in both themes', () {
    for (final colors in [BaseColors.light, BaseColors.dark]) {
      expect(
        contrast(colors.contentPrimary, colors.backgroundPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(colors.contentSecondary, colors.backgroundPrimary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(colors.contentInverse, colors.backgroundInverse),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('button invokes enabled action and disables loading action', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseThemeWidget(
            data: const BaseLightThemeData(),
            child: Column(
              children: [
                BaseButtonWidget.label(
                  label: 'Continue',
                  onPressed: () => presses++,
                ),
                BaseButtonWidget.label(
                  label: 'Loading',
                  isLoading: true,
                  onPressed: () => presses++,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(presses, 1);
    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.pump();
    expect(presses, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selection exposes a tap action and emits changed value', (
    tester,
  ) async {
    bool? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseSelectionWidget(
            label: 'Notifications',
            value: false,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Notifications'));
    await tester.pump();
    expect(selected, isTrue);
  });

  testWidgets('segmented progress rejects negative and nonfinite values', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BaseProgressWidget(
            semanticLabel: 'Progress',
            segments: [
              BaseProgressSegment(value: -1, color: Colors.red),
              BaseProgressSegment(value: double.infinity, color: Colors.blue),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark text uses semantic color at accessible scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BaseThemeWidget(
            data: BaseDarkThemeData(),
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(2)),
              child: BaseTextWidget('Accessible'),
            ),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('Accessible'));
    expect(text.style?.color, const Color(0xFFFFFFFF));
    expect(tester.takeException(), isNull);
  });
}

double contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}
