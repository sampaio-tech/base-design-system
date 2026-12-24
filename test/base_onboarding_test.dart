import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FixtureWidget extends StatelessWidget {
  const _FixtureWidget(this.child, {this.direction = TextDirection.ltr});
  final Widget child;
  final TextDirection direction;
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: BaseThemeWidget(
        data: const BaseLightThemeData(),
        child: Directionality(textDirection: direction, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'exclusive tile cancels, activates from keyboard and announces selection',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _FixtureWidget(
          BaseChoiceTileWidget(
            title: const Text('Alpha'),
            leading: const Icon(Icons.star),
            selected: true,
            onTap: () => taps++,
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Alpha')),
      );
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(
        tester.getSemantics(find.text('Alpha')),
        matchesSemantics(
          isChecked: true,
          hasSelectedState: true,
          isSelected: true,
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
          label: 'Alpha',
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, 1);
    },
  );
  testWidgets(
    'odd grid and units dispatch typed values in a narrow right-to-left column',
    (tester) async {
      String? choice;
      int? unit;
      await tester.pumpWidget(
        _FixtureWidget(
          SizedBox(
            width: 300,
            child: Column(
              children: [
                BaseChoiceGridWidget<String>(
                  choices: [
                    for (final name in ['A', 'B', 'C'])
                      BaseIconChoice(
                        value: name,
                        label: Text(name),
                        leading: const Icon(Icons.star),
                      ),
                  ],
                  selected: const {'B'},
                  multiple: true,
                  onChange: (value) => choice = value,
                ),
                BaseUnitSelectorWidget<int>(
                  options: const [
                    (value: 5, label: 'X'),
                    (value: 10, label: 'Y'),
                  ],
                  selected: 5,
                  onChange: (value) => unit = value,
                ),
              ],
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );
      await tester.tap(find.text('C'));
      await tester.tap(find.text('Y'));
      await tester.pumpAndSettle();
      expect(choice, 'C');
      expect(unit, 10);
    },
  );
  testWidgets(
    'ruler honors bounds, localized semantics, keyboard direction and cancellation',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final changes = <int>[];
      await tester.pumpWidget(
        _FixtureWidget(
          SizedBox(
            width: 360,
            child: BaseRulerWidget(
              value: 4,
              step: 2,
              maximum: 4,
              factor: 1,
              unit: 'X',
              formatValue: (value) => value.toStringAsFixed(1),
              focusNode: focus,
              onChange: changes.add,
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(changes, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(changes, [2]);
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.byType(BaseRulerWidget)) +
            const Offset(240, 155),
      );
      await gesture.moveBy(const Offset(-25, 0));
      await gesture.moveBy(const Offset(-95, 0));
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(changes, [2, 2, 4]);
      expect(
        tester
            .getSemantics(
              find.byWidgetPredicate(
                (widget) =>
                    widget is Semantics && widget.properties.value == '4.0 X',
              ),
            )
            .value,
        '4.0 X',
      );
    },
  );
  testWidgets('review offers distinct edit and toggle actions', (tester) async {
    var edits = 0;
    final toggles = <bool>[];
    await tester.pumpWidget(
      _FixtureWidget(
        Column(
          children: [
            BaseReviewRowWidget(
              title: const Text('First'),
              detail: const Text('A'),
              leading: const Icon(Icons.star),
              action: BaseReviewEdit(() => edits++),
            ),
            BaseReviewRowWidget(
              title: const Text('Second'),
              detail: const Text('B'),
              leading: const Icon(Icons.star),
              action: BaseReviewToggle(false, toggles.add),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('First'));
    await tester.tap(find.text('Second'));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(edits, 1);
    expect(toggles, [true, true]);
  });
  testWidgets(
    'header, input focus, submit and disabled footer stay independent',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final events = <String>[];
      await tester.pumpWidget(
        _FixtureWidget(
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: BaseStepHeaderWidget(
                  page: 2,
                  count: 5,
                  label: 'Stage',
                  onPrevious: () => events.add('previous'),
                ),
              ),
              SliverToBoxAdapter(
                child: BaseDisplayInputWidget(
                  focusNode: focus,
                  hint: 'Entry',
                  onSubmitted: events.add,
                ),
              ),
              BaseStepActionsWidget(
                primary: 'Go',
                onPressed: null,
                secondary: 'Skip',
                onSecondary: () => events.add('skip'),
              ),
            ],
          ),
        ),
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .4,
      );
      await tester.enterText(find.byType(TextField), 'abc');
      expect(focus.hasFocus, true);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.tap(find.text('Go'));
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(events, ['abc', 'previous', 'skip']);
    },
  );
  testWidgets('wheel scrolls and follows external selection', (tester) async {
    final changes = <int>[];
    for (final value in [2, 7]) {
      await tester.pumpWidget(
        _FixtureWidget(
          BaseWheelGroupWidget(
            children: [
              Expanded(
                child: BaseValueWheelWidget(
                  start: 1,
                  end: 9,
                  value: value,
                  onChange: changes.add,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final wheel = find.byType(ListWheelScrollView);
      expect(
        (tester.widget<ListWheelScrollView>(wheel).controller!
                as FixedExtentScrollController)
            .selectedItem,
        value - 1,
      );
      if (value == 2) {
        await tester.drag(wheel, const Offset(0, -65));
        await tester.pumpAndSettle();
        expect(changes, isNotEmpty);
      }
    }
  });
}
