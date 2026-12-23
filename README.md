# Base Design System for Flutter

A reusable, original Flutter design system inspired by the Base visual language and the architecture of the Sampaio Tech iOS design system.

The package provides typed semantic colors, typography, sizing and class-based widgets, with an independent example. It is not an official Uber package.

```dart
import 'package:base_design_system/base_design_system.dart';

final theme = const BaseLightThemeData();

BaseThemeWidget(
  data: theme,
  child: BaseButtonWidget.label(
    label: 'Continue',
    onPressed: () {},
  ),
);
```

Use the theme's `toMaterialTheme()` for background platform controls and `BaseThemeWidget` for semantic component access. Select `BaseDarkThemeData` for dark mode. A consumer can override its accent through `BaseColors.light.withAccent()` or supply its own licensed font to `BaseTypography`.

Run `flutter test` in this package and in `example`. Run `flutter run -d chrome` within `example` where the Flutter web platform is available. See `docs/reference_audit.md`, `docs/architecture_conformance.md`, `docs/component_coverage.md`, `docs/interaction_contracts.md`, `docs/iconography.md`, and `docs/showcase_coverage.md`.
