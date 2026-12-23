import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tab selection and disabled behavior are distinct', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseTabsWidget(
            tabs: const [
              BaseTab(value: 'overview', label: 'Overview'),
              BaseTab(value: 'history', label: 'History'),
              BaseTab(value: 'disabled', label: 'Disabled', enabled: false),
            ],
            value: 'overview',
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    final buttons = tester
        .widgetList<TextButton>(find.byType(TextButton))
        .toList();
    expect(buttons.last.onPressed, isNull);
    await tester.tap(find.text('History'));
    await tester.pump();
    expect(selected, 'history');
    expect(tester.takeException(), isNull);
  });

  testWidgets('native button has visible focus and keyboard activation', (
    tester,
  ) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseButtonWidget.label(
            label: 'Activate',
            focusNode: focusNode,
            onPressed: () => presses++,
          ),
        ),
      ),
    );
    focusNode.requestFocus();
    await tester.pump();
    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(
      button.style!.side!.resolve({WidgetState.focused}),
      const BorderSide(color: Color(0xFF276EF1), width: 2),
    );
    expect(focusNode.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(presses, 1);
  });

  testWidgets('slider reports a value within its configured range', (
    tester,
  ) async {
    double selected = 5;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => BaseSliderWidget(
              label: 'Intensity',
              value: selected,
              min: 0,
              max: 10,
              divisions: 10,
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.byType(Slider)) + const Offset(100, 0),
    );
    await tester.pump();
    expect(selected, greaterThan(5));
    expect(selected, lessThanOrEqualTo(10));
  });

  testWidgets(
    'compact right-to-left layout supports large text without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(2)),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      BaseNavigationHeaderWidget(
                        title: 'Long header',
                        actions: [
                          BaseButtonWidget.icon(
                            icon: Icons.search,
                            semanticLabel: 'Search',
                          ),
                          BaseButtonWidget.icon(
                            icon: Icons.menu,
                            semanticLabel: 'Menu',
                          ),
                        ],
                      ),
                      BaseListItemWidget(
                        title: 'A long title',
                        subtitle: 'An accessible subtitle',
                        trailing: BaseBadgeWidget(label: 'Active'),
                      ),
                      BaseSnackbarWidget(
                        message: 'Your changes have been saved successfully',
                      ),
                      BaseTabsWidget(
                        tabs: [
                          BaseTab(value: 'first', label: 'First item'),
                          BaseTab(value: 'second', label: 'Second item'),
                          BaseTab(value: 'third', label: 'Third item'),
                        ],
                        value: 'first',
                        onChanged: null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('snackbar action and dialog cancellation are callable', (
    tester,
  ) async {
    var undone = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                BaseSnackbarWidget(
                  message: 'Saved',
                  actionLabel: 'Undo',
                  onAction: () => undone = true,
                ),
                BaseButtonWidget.label(
                  label: 'Open',
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => BaseDialogWidget(
                      title: 'Confirm',
                      description: 'Confirm the action.',
                      actions: [
                        BaseButtonWidget.label(
                          label: 'Cancel',
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Undo'));
    expect(undone, isTrue);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsNothing);
  });
  testWidgets('scrollable tabs reach items outside compact viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseTabsWidget(
            tabs: const [
              BaseTab(value: 'one', label: 'Overview'),
              BaseTab(value: 'two', label: 'Activity history'),
              BaseTab(value: 'three', label: 'Saved preferences'),
              BaseTab(value: 'four', label: 'Recent achievements'),
            ],
            value: 'one',
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    for (
      var swipe = 0;
      swipe < 8 &&
          scrollable.position.pixels < scrollable.position.maxScrollExtent - 1;
      swipe++
    ) {
      final gesture = await tester.startGesture(const Offset(270, 24));
      for (var step = 0; step < 6; step++) {
        await gesture.moveBy(const Offset(-35, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }
    expect(
      scrollable.position.pixels,
      closeTo(scrollable.position.maxScrollExtent, 1),
    );
    await tester.tap(find.text('Recent achievements'));
    expect(selected, 'four');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'field label remains available and disabled slider has no action',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                BaseTextFieldWidget(
                  label: 'Account name',
                  hint: 'Enter a name',
                ),
                BaseSliderWidget(
                  label: 'Intensity',
                  value: 5,
                  min: 0,
                  max: 10,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Account name')), findsWidgets);
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('button activates on release and cancels an outside drag', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseButtonWidget.label(
            label: 'Confirm action',
            onPressed: () => calls++,
          ),
        ),
      ),
    );
    final target = find.text('Confirm action');
    final pressed = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, 0);
    await pressed.up();
    await tester.pump();
    expect(calls, 1);
    final canceled = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 100));
    await canceled.moveBy(const Offset(400, 400));
    await canceled.up();
    await tester.pump();
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });
}
