import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'press feedback cancels, holds once, supports keyboard and disables',
    (tester) async {
      var taps = 0, holds = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      Future<void> mount(bool enabled) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BasePressButtonWidget(
                focusNode: focus,
                onPressed: enabled ? () => taps++ : null,
                onLongPress: () => holds++,
                child: const Text('Run'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await mount(true);
      final action = find.byType(FilledButton);
      final opacity = find
          .descendant(
            of: find.byType(BasePressButtonWidget),
            matching: find.byType(AnimatedOpacity),
          )
          .first;
      double alpha() =>
          tester.renderObject<RenderAnimatedOpacity>(opacity).opacity.value;
      final gesture = await tester.startGesture(tester.getCenter(action));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(alpha(), inExclusiveRange(.68, 1));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(alpha(), 1);
      expect(taps, 0);
      await tester.longPress(action);
      await tester.pumpAndSettle();
      expect(holds, 1);
      expect(taps, 0);
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, 1);
      await mount(false);
      expect(
        tester
            .getSemantics(action)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
      await tester.tap(action);
      await tester.longPress(action);
      await tester.pumpAndSettle();
      expect((taps, holds), (1, 1));
    },
  );
  testWidgets('selection reverses in flight and honors reduced motion', (
    tester,
  ) async {
    Future<void> render(bool selected, {bool reduced = false}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Scaffold(
              body: BaseChoiceTileWidget(
                multiple: true,
                selected: selected,
                onTap: () {},
                title: const Text('Citrus'),
                leading: const Icon(Icons.circle),
              ),
            ),
          ),
        ),
      );
    }

    final indicator = find.byType(BaseSelectionMotionWidget);
    double alpha() => tester
        .renderObject<RenderAnimatedOpacity>(
          find.descendant(
            of: indicator,
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity
        .value;
    await render(false);
    expect(alpha(), 0);
    await render(true);
    await tester.pump(const Duration(milliseconds: 55));
    final part = alpha();
    expect(part, inExclusiveRange(0, 1));
    await render(false);
    await tester.pump(const Duration(milliseconds: 40));
    expect(alpha(), inExclusiveRange(0, part));
    await render(true);
    await tester.pumpAndSettle();
    expect(alpha(), 1);
    await render(false, reduced: true);
    await tester.pump();
    expect(alpha(), 0);
  });
  testWidgets(
    'reduced motion presents new content immediately and preserves updates',
    (tester) async {
      Future<void> render(List<int> steps, String label) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: BaseFlowWidget<int>(
                steps: steps,
                onBack: () {},
                builder: (context, step) =>
                    Scaffold(body: Text('$label $step')),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      await render([1], 'Page');
      await render([1, 2], 'Page');
      expect(tester.getTopLeft(find.text('Page 2')).dx, 0);
      await render([1, 2], 'Edited');
      expect(find.text('Edited 2'), findsOneWidget);
    },
  );
}
