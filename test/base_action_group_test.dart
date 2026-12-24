import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'group exposes independent enabled actions and 48 point targets with reduced motion',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: BaseActionGroupWidget(
                  actions: [
                    (label: 'Reset', onPressed: null, prominent: false),
                    (label: 'Pause', onPressed: () => calls++, prominent: true),
                    (
                      label: 'Skip',
                      onPressed: () => calls += 10,
                      prominent: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Reset')),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
      expect(
        tester.getSemantics(find.text('Pause')),
        isSemantics(
          isButton: true,
          hasSelectedState: false,
          hasTapAction: true,
        ),
      );
      for (final button in find.byType(FilledButton).evaluate()) {
        expect(button.size!.height, greaterThanOrEqualTo(48));
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls, 1);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(calls, 11);
      for (final opacity in tester.widgetList<AnimatedOpacity>(
        find.descendant(
          of: find.byType(BaseActionGroupWidget),
          matching: find.byType(AnimatedOpacity),
        ),
      )) {
        expect(opacity.duration, Duration.zero);
      }
    },
  );
}
