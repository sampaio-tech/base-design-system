# Component coverage

The third milestone expands the public widget set with vector icons, illustrations and four reusable onboarding patterns. Coverage is tracked independently of app screen replication.

| Family | Implemented | Remaining |
| --- | --- | --- |
| Foundations | Semantic light/dark palettes, typography, spacing, radius, motion tokens, configurable accent, inherited and animated themes | Comprehensive palette transition and token parity tests |
| Actions | Text/icon buttons, primary/secondary/tertiary/destructive, loading/disabled/focus, keyboard activation | Split buttons, button groups, alternate shapes |
| Content | Text, adaptive list item, card, section header, avatar, badge, selectable media tile | Image cards, expandable list, separators with advanced variants |
| Input | Labeled text field, search field, checkbox/radio/toggle selection, numeric stepper, slider, date wheel | Search suggestions, multiline variants, date/time input, form wizard |
| Selection | Chips, segmented control, selected cards, option cards, scrollable tabs | Multi-selection groups, programmatic tab scroll positioning |
| Navigation | Adaptive header, bottom navigation, action dock, tabs | Scroll behavior, drawers, nested navigation patterns |
| Feedback | Empty state, banner, sheet, snackbar content, dialog, skeleton | Popover, comprehensive state announcements |
| Data visualization | Linear segmented progress, ring progress | Metric card, legend, bar/line charts, chart axes, accessible descriptions |
| Media | Avatar with fallback, typed vector icons and illustrations | Image loading/failure, photo and recording control layouts |
| Composition | Generic slots, inline and stacked step indicator, standard and onboarding wizard shell support app composition | Calendar, schedule, grid, table, reorder controls, plan comparisons, price timelines |
| Platforms | Phone-size actual Flutter widget rendering, selected compact/RTL/high text-scale layouts | Comprehensive component accessibility matrix, native iOS/Android, tablet/desktop responsive, watch-sized controls |

Incremental regression tests exercise palette contrast, controls, input, layout and real example interactions. The package intentionally uses the native platform's focus, dialog routing, snackbar routing and slider mechanics. It does not claim comprehensive component, device or design-language parity.
