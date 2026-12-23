# Base Design System

## Scope

This package implements reusable Flutter UI primitives inspired by publicly documented Base design concepts. Keep all app-specific business logic, sample assets and examples outside the library. Do not include proprietary fonts, brand marks, customer data or private design reference documents.

## Engineering standards

- Read the package export structure and closest existing component before editing.
- Write code, tests, documentation, identifiers and default copy in English.
- Implement every reusable widget as a dedicated class; names end in Widget and files end in _widget.dart. Do not extract widget builders into helper methods.
- Model all package-owned variants as immutable sealed classes with const concrete variants; do not declare enums. Model reusable sizing, spacing, radii and motion as typed const token classes rather than primitive static token holders. Use reference pattern for theme inheritance and composition.
- Prefer const constructors, typed immutable inputs, semantic theme tokens, explicit callback state transitions, and independently testable APIs. Avoid hard-coded component colors, comments and untyped state maps.
- Preserve accessibility, light and dark themes, right-to-left layout, focus visibility, meaningful semantic labels and 48 logical pixel touch targets.
- Add regression coverage to the package and exercise the actual example for integrated behavior.
- Keep the package free of app logic and large generated outputs. Use Flutter formatting, analyzer and tests before an authorized Conventional Commit.
- Remove temporary preview captures, SDK caches and build outputs after verification. Preserve source, licenses and dependency locks.
