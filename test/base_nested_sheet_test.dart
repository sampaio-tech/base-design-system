import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'local sheet leaves host controls accessible and returns its typed result',
    (tester) async {
      const handle = ValueKey('handle');
      final local = GlobalKey<NavigatorState>();
      int? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: TextButton(
              onPressed: () => local.currentState!.pop(17),
              child: const Text('Close local'),
            ),
            body: Navigator(
              key: local,
              pages: const [
                MaterialPage<void>(child: Scaffold(body: Text('Library'))),
              ],
              onDidRemovePage: (_) {},
            ),
          ),
        ),
      );
      final context = tester.element(find.text('Library'));
      final future = BaseAdaptiveSheetWidget.show<int>(
        context,
        useRootNavigator: false,
        materialHandle: const SizedBox(key: handle, height: 48),
        padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
        usePrimarySurface: true,
        child: const Text('Options'),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(handle)).height, 48);
      expect(find.text('Options'), findsOneWidget);
      expect(find.text('Close local').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Close local'));
      await tester.pumpAndSettle();
      result = await future;
      expect(result, 17);
      expect(find.text('Options'), findsNothing);
      expect(find.text('Library'), findsOneWidget);
    },
  );

  testWidgets(
    'Cupertino scrim is opt-in and cancels without committing',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Home'))),
      );
      for (final tint in <Color?>[null, Colors.black54]) {
        final future = BaseAdaptiveSheetWidget.show<int>(
          tester.element(find.text('Home')),
          cupertinoBarrierColor: tint,
          preferredHeight: 208,
          child: const Text('Select'),
        );
        await tester.pumpAndSettle();
        final route = ModalRoute.of(tester.element(find.text('Select')))!;
        expect(
          route.barrierColor?.toARGB32(),
          (tint ?? Colors.transparent).toARGB32(),
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Select'), findsNothing);
        expect(await future, isNull);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
