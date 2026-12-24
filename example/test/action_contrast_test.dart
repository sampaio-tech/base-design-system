import 'package:flutter/services.dart';
import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'primary actions keep geometry and enabled semantics in $brightness',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.runAsync(() async {
          for (final family in [
            'UberMove-Bold',
            'UberMoveText-Regular',
            'UberMoveText-Medium',
            'UberMoveText-Bold',
          ]) {
            final weight = family.endsWith('Bold') ? 'Bold' : 'Regular';
            await (FontLoader(family)
                  ..addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf')))
                .load();
          }
          await (FontLoader('Inter')
                ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
                ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
              .load();
          await (FontLoader('RecipeAction')..addFont(
                rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'),
              ))
              .load();
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
        final dark = brightness == Brightness.dark;
        for (final (step, journey, top, height)
            in <(int?, JourneyStep?, double, double)>[
              (8, null, 756, 56),
              (null, const Trial(), 713, 58),
              (null, const Welcome(), 692, 58),
            ]) {
          await tester.pumpWidget(
            ExampleApplicationWidget(
              key: UniqueKey(),
              initialBrightness: brightness,
              gymStart: step,
              journey: journey,
              locale: const Locale('pt'),
            ),
          );
          await tester.pumpAndSettle();
          final button = find.byType(FilledButton);
          expect(tester.getRect(button), Rect.fromLTWH(20, top, 350, height));
          final style = tester.widget<FilledButton>(button).style!;
          final label = style.textStyle!.resolve({})!;
          final foreground = style.foregroundColor!.resolve({})!;
          if (journey is Welcome || journey is Trial) {
            final background = style.backgroundColor!.resolve({})!;
            expect(label.fontWeight, FontWeight.w800);
            expect(label.fontSize, 18);
            expect(foreground, dark ? const Color(0xff101831) : Colors.white);
            expect(
              background,
              dark ? const Color(0xff90baff) : const Color(0xff2252d9),
            );
            final foregroundLuminance = foreground.computeLuminance();
            final backgroundLuminance = background.computeLuminance();
            final contrast = dark
                ? (backgroundLuminance + .05) / (foregroundLuminance + .05)
                : (foregroundLuminance + .05) / (backgroundLuminance + .05);
            expect(contrast, greaterThanOrEqualTo(4.5));
            expect(
              tester.getSemantics(button),
              isSemantics(
                isButton: true,
                hasTapAction: true,
                isEnabled: true,
                hasEnabledState: true,
              ),
            );
          } else {
            expect(label.fontWeight, dark ? FontWeight.bold : FontWeight.w500);
            expect(foreground, dark ? Colors.black : Colors.white);
          }
          expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
        }
        await tester.pumpWidget(
          ExampleApplicationWidget(
            key: UniqueKey(),
            initialBrightness: brightness,
            gymStart: 3,
          ),
        );
        await tester.pumpAndSettle();
        for (final choice in ['Chest', 'Back']) {
          await tester.tap(find.text(choice));
          await tester.pumpAndSettle();
        }
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
      },
    );
  }
}
