# Reference audit

This is a new independent Flutter package. It does not contain proprietary Uber fonts, icon assets, brand marks, source code, or application-specific product logic.

## Architecture source

The public iOS design system was inspected at upstream commit `10dd6be22f4ca9b3b3348664477e2ae8b03da3a7` (https://github.com/sampaio-tech/iOS-design-system). Its package entry point, nested export structure, theme settings, semantic colors, typography, widget variants, lint configuration and development skills informed this package. Class-based widgets use the project-specific Widget suffix and filenames end in _widget.dart. Flutter's native text and accessibility APIs are retained.

## Visual sources

- [Base overview](https://base.uber.com/6d2425e9f/v/0/p/294ab4-base-design-system)
- [Typography](https://base.uber.com/6d2425e9f/v/56139/p/976582-typography/b/98142c)
- [Accessibility](https://base.uber.com/6d2425e9f/v/56139/p/4462ce-a11y-first-process)
- [Buttons](https://base.uber.com/6d2425e9f/v/0/p/756216-button/b/49b497)
- [Navigation header](https://base.uber.com/6d2425e9f/v/0/p/34a642-navigation-header)
- [Bottom navigation](https://base.uber.com/6d2425e9f/v/0/p/1413a0-bottom-navigation/b/064275)
- [Text field](https://base.uber.com/6d2425e9f/p/51073e-text-field)
- [Sheet](https://base.uber.com/6d2425e9f/v/0/p/033e0d-sheet)
- [Corner radius](https://base.uber.com/6d2425e9f/p/4420d2-corner-radius-20)

Design language: monochrome primary actions, inversion in dark theme, semantic color, clear hierarchy, 4-point rhythm, readable body text, 48 logical pixel minimum interactive controls, compact lists, intentional filled/outlined surfaces, visible selection and focus. The package's color values are independently chosen from the references, not a claim of exact proprietary token parity. Font family is configurable.

Public component documentation is consulted for reference. The example is a synthetic diary, not a production product or a copy of a third-party app.

## Interaction references

- [Button groups and tabs distinctions](https://base.uber.com/6d2425e9f/p/83b31b-button-group)
- [Snackbar](https://base.uber.com/6d2425e9f/p/72a605-snackbar)
- [Full-screen modal](https://base.uber.com/6d2425e9f/p/81b842-modal-full-screen)

Tabs navigate between sibling content, rather than filtering the same view. Feedback messages confirm user actions, avoid truncation, and reserve tertiary emphasis for optional actions. Confirmation dialogs keep context and prioritize a clear action and accessible cancellation. These widgets are original implementations with independently selected visual tokens.
