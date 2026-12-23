import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'sealed variants remain canonical const objects and preserve typography tokens',
    () {
      const role = BaseMediumHeadingTextRole();
      expect(identical(role, BaseTextRole.headingMedium), isTrue);
      expect(
        identical(const BasePrimaryButtonKind(), BaseButtonKind.primary),
        isTrue,
      );
      expect(
        identical(const BaseMediumButtonSize(), BaseButtonSize.medium),
        isTrue,
      );
      expect(identical(const BaseSoftCardStyle(), BaseCardStyle.soft), isTrue);
      expect(
        identical(
          const BaseCheckboxSelectionKind(),
          BaseSelectionKind.checkbox,
        ),
        isTrue,
      );
      expect(
        identical(const BaseSecondaryTextTone(), BaseTextTone.secondary),
        isTrue,
      );
      expect(
        identical(const BaseWarningMessageKind(), BaseMessageKind.warning),
        isTrue,
      );
      const typography = BaseTypography();
      final style = typography.style(role);
      expect(style.fontSize, 24);
      expect(style.height, 32 / 24);
      expect(style.fontWeight, FontWeight.w700);
      expect(identical(style, typography.style(role)), isTrue);
      expect(
        const BaseTypography(fontFamily: 'Example').style(role).fontFamily,
        'Example',
      );
      expect(BaseButtonSize.medium.height, 52);
    },
  );

  testWidgets(
    'concrete const variant and compatibility alias render identical semantic styles',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                BaseTextWidget(
                  'Concrete',
                  role: BaseMediumHeadingTextRole(),
                  tone: BaseSecondaryTextTone(),
                ),
                BaseTextWidget(
                  'Alias',
                  role: BaseTextRole.headingMedium,
                  tone: BaseTextTone.secondary,
                ),
                BaseButtonWidget.label(
                  label: 'Concrete button',
                  kind: BasePrimaryButtonKind(),
                  size: BaseMediumButtonSize(),
                ),
              ],
            ),
          ),
        ),
      );
      final concrete = tester.widget<Text>(find.text('Concrete')).style!;
      final alias = tester.widget<Text>(find.text('Alias')).style!;
      expect(concrete, alias);
      expect(
        tester.getSize(find.byType(TextButton)).height,
        greaterThanOrEqualTo(52),
      );
      expect(tester.takeException(), isNull);
    },
  );
  test('spacing, radius, motion and palettes use canonical sealed tokens', () {
    expect(identical(const BaseLargeSpacing(), BaseSpacing.large), isTrue);
    expect(BaseSpacing.large.value, 16);
    expect(BaseSpacing.large.insets, const EdgeInsets.all(16));
    expect(identical(const BaseExtraLargeRadius(), BaseRadius.card), isTrue);
    expect(BaseRadius.card.value, 16);
    expect(
      BaseRadius.card.borderRadius,
      const BorderRadius.all(Radius.circular(16)),
    );
    expect(identical(const BaseShortMotion(), BaseMotion.short), isTrue);
    expect(BaseMotion.short.duration, const Duration(milliseconds: 120));
    expect(identical(const BaseLightColors(), BaseColors.light), isTrue);
    expect(identical(const BaseDarkColors(), BaseColors.dark), isTrue);
    final branded = BaseColors.dark.withAccent(Colors.orange);
    expect(branded, isA<BaseDarkColors>());
    expect(branded.backgroundPrimary, Colors.black);
    expect(branded.accent, Colors.orange);
  });

  test('theme tween retains contrast at light and dark transition', () {
    const light = BaseLightThemeData();
    const dark = BaseDarkThemeData();
    expect(
      identical(BaseThemeData.interpolate(light, dark, 0.25), light),
      isTrue,
    );
    expect(
      identical(BaseThemeData.interpolate(light, dark, 0.75), dark),
      isTrue,
    );
    final branded = BaseLightThemeData(
      colors: BaseColors.light.withAccent(Colors.orange),
    );
    final middle = BaseThemeData.interpolate(light, branded, 0.5);
    expect(middle.brightness, Brightness.light);
    expect(
      middle.colors.accent,
      Color.lerp(BaseColors.light.accent, Colors.orange, 0.5),
    );
  });

  testWidgets(
    'inherited theme is available to descendants and animated theme updates',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BaseAnimatedThemeWidget(
            data: BaseLightThemeData(),
            child: BaseTextWidget('Themed'),
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Themed')).style!.color,
        Colors.black,
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: BaseAnimatedThemeWidget(
            data: BaseDarkThemeData(),
            child: BaseTextWidget('Themed'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('Themed')).style!.color,
        Colors.white,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
