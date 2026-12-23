import 'package:base_design_system/base_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('roles select display, interface and fallback families', () {
    const typography = BaseTypography(
      fontFamily: 'Default',
      displayFamily: 'Title',
      textFamily: 'Body',
      labelFamily: 'Action',
      emphasisFamily: 'Strong',
    );
    expect(
      typography.style(BaseTextRole.onboardingHeading).fontFamily,
      'Title',
    );
    expect(typography.style(BaseTextRole.paragraphMedium).fontFamily, 'Body');
    expect(typography.style(BaseTextRole.labelLarge).fontFamily, 'Action');
    expect(typography.style(BaseTextRole.emphasis).fontFamily, 'Strong');
    expect(typography.style(BaseTextRole.caption).fontFamilyFallback, [
      'Default',
    ]);
    expect(
      const BaseTypography(
        fontFamily: 'Legacy',
      ).style(BaseTextRole.headingMedium).fontFamily,
      'Legacy',
    );
    expect(
      const BaseLightThemeData(
        typography: typography,
      ).toMaterialTheme().textTheme.headlineLarge?.fontFamily,
      'Title',
    );
  });
}
