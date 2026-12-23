import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'consumer resolves actual packaged vector assets and typed icon semantics',
    (tester) async {
      await tester.runAsync(() async {
        final allPaths = [
          ...BaseIconData.publicValues.map((icon) => icon.path),
          ...BaseIconData.originalValues.map((icon) => icon.path),
          ...BaseIllustrationData.values.map(
            (illustration) => illustration.path,
          ),
        ];
        expect(allPaths.length, 88);
        expect(allPaths.toSet().length, allPaths.length);
        for (final path in allPaths) {
          final source = await rootBundle.loadString(
            'packages/base_design_system/$path',
          );
          expect(source, contains('<svg'));
          if (path.contains('chevron-') && path.endsWith('-small.svg')) {
            expect(
              source,
              isNot(contains('fill="white"')),
              reason: 'Tintable icons must not have an opaque canvas',
            );
          }
        }
      });
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BaseThemeWidget(
              data: BaseDarkThemeData(),
              child: Column(
                children: [
                  BaseIconWidget(BaseIconData.search, semanticLabel: 'Search'),
                  BaseIllustrationWidget(
                    BaseIllustrationData.coffee,
                    semanticLabel: 'Coffee',
                  ),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: BaseIconWidget(BaseIconData.back),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(BaseIconWidget).first),
        const Size(24, 24),
      );
      expect(find.bySemanticsLabel('Search'), findsOneWidget);
      expect(find.bySemanticsLabel('Coffee'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
