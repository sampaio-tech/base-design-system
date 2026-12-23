# Architecture conformance

Reference: [Sampaio Tech iOS Design System](https://github.com/sampaio-tech/iOS-design-system/tree/10dd6be22f4ca9b3b3348664477e2ae8b03da3a7).

| Reference pattern | Base implementation |
| --- | --- |
| Public package entry, src exports, theme and widget exports | Matching nested barrel structure; public imports remain package:base_design_system/base_design_system.dart |
| Sealed button sizes/colors/label weights with const concrete classes | Button kind and size, typography roles, text tones, card and selection styles, message kinds are sealed const variants |
| Const typography values as theme data | Each text role carries a canonical const TextStyle; optional consumer font override is applied only when configured |
| Immutable light/dark color families and typed themes | Sealed BaseColors with concrete const light/dark/custom variants, sealed BaseThemeData and color copy/interpolation |
| IosTheme facade, IosInheritedTheme, IosThemeDataTween and IosAnimatedTheme | Separate BaseThemeWidget, BaseInheritedThemeWidget, BaseThemeDataTween and BaseAnimatedThemeWidget; inheritance wraps routes and uses context fallback |
| Constant settings and typed sizing | Sealed spacing, radius and motion families, concrete const points/insets/borders/durations, no flat primitive token holder |
| Const widget constructors, API variants, dedicated widget classes | Base widgets expose named variants and slots, preserve Widget suffix and _widget.dart filename; no reusable widget-returning helper methods |
| Ordinary Flutter controls and explicit state changes | Callbacks express consumer changes; framework focus, slider, dialog and text input behavior are retained |

Deliberate differences: Base uses accessible Material primitives and the Base visual language, rather than copying Cupertino-specific controls or iOS app-themed assets. Light/dark theme transitions switch semantic palettes atomically at the transition midpoint to avoid transient loss of contrast; same-brightness color customization interpolates. Reduced motion skips the theme tween. New package-owned enums are not permitted. Flutter-provided enums and framework-required callbacks are not replaced. Typed const named aliases preserve existing enum-like names for selection while explicit const concrete constructors are available. Numeric token callers use concrete constant fields or typed instance values. No proprietary fonts or icons are distributed.

The reference's architecture includes a broader app-specific palette taxonomy, UIKit-inspired controls, elaborate component theming, dependencies and per-widget skills. This package does not copy those app-specific layers or claim complete reference parity. Further review includes theme interpolation edge cases, reusable component-level sizes and state styles, and independent component conformance tests as new families are implemented.
