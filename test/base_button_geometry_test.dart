import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loading label and adjacent action maintain identical geometry', (
    tester,
  ) async {
    var loading = false;
    var presses = 0;
    var holds = 0;
    const firstKey = ValueKey('first');
    const secondKey = ValueKey('second');
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BaseButtonWidget.label(
                    key: firstKey,
                    label: 'Save preferences',
                    assetIcon: BaseIconData.check,
                    isLoading: loading,
                    onPressed: () => presses++,
                    onLongPressed: () => holds++,
                  ),
                  const SizedBox(width: 8),
                  BaseButtonWidget.label(
                    key: secondKey,
                    label: 'Cancel',
                    onPressed: () {},
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    final first = tester.getRect(find.byKey(firstKey));
    final second = tester.getRect(find.byKey(secondKey));
    update(() => loading = true);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getRect(find.byKey(firstKey)), first);
    expect(tester.getRect(find.byKey(secondKey)), second);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byKey(firstKey));
    await tester.longPress(find.byKey(firstKey));
    await tester.pump();
    expect(presses, 0);
    expect(holds, 0);
    update(() => loading = false);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(firstKey)), first);
    expect(tester.getRect(find.byKey(secondKey)), second);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'long press fires once without tap and is exposed as a native semantic action',
    (tester) async {
      var taps = 0;
      var holds = 0;
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BaseButtonWidget.label(
              label: 'More options',
              onPressed: () => taps++,
              onLongPressed: () => holds++,
            ),
          ),
        ),
      );
      final button = find.byType(TextButton);
      final data = tester.getSemantics(button).getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.hasAction(SemanticsAction.longPress), isTrue);
      await tester.longPress(button);
      await tester.pumpAndSettle();
      expect(holds, 1);
      expect(taps, 0);
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(300, 300));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(holds, 1);
      expect(taps, 0);
      await tester.tap(button);
      expect(taps, 1);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets('disabled button does not advertise or trigger long press', (
    tester,
  ) async {
    var holds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BaseButtonWidget.label(
            label: 'Unavailable',
            onLongPressed: () => holds++,
          ),
        ),
      ),
    );
    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.onPressed, isNull);
    expect(button.onLongPress, isNull);
    await tester.longPress(find.byType(TextButton));
    expect(holds, 0);
  });
  testWidgets('scrolling the surrounding list cancels tap and hold', (
    tester,
  ) async {
    var taps = 0;
    var holds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              BaseButtonWidget.label(
                label: 'Context action',
                onPressed: () => taps++,
                onLongPressed: () => holds++,
              ),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(TextButton)),
    );
    for (var index = 0; index < 6; index++) {
      await gesture.moveBy(const Offset(0, -25));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 650));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));
    expect(taps, 0);
    expect(holds, 0);
    expect(tester.takeException(), isNull);
  });
}
