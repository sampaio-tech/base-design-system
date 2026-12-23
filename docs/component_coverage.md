# Component coverage

This initial milestone provides 21 reusable widget classes plus typed theme foundations. Coverage is tracked independently of app screen replication.

| Family | Implemented | Remaining |
| --- | --- | --- |
| Foundations | Semantic light/dark palettes, typography, spacing, radius, motion tokens, configurable accent, inherited theme | Full theme animation and comprehensive token parity |
| Actions | Text/icon buttons, primary/secondary/tertiary/destructive, loading/disabled/focus | Split buttons, button groups, alternate shapes, richer focus testing |
| Content | Text, list item, card, section header, avatar, badge | Image cards, expandable list, separators with advanced variants |
| Input | Text field, search field, checkbox/radio/toggle selection, numeric stepper | Slider, search suggestions, multiline variants, date/time input, form wizard |
| Selection | Chips, segmented control, selected cards | Tabs with scroll, multi-selection groups, component states and accessibility |
| Navigation | Header, bottom navigation, action dock | Scroll behavior, drawers, nested navigation patterns |
| Feedback | Empty state, banner, sheet | Snackbar, dialog, popover, skeleton, state announcements |
| Data visualization | Linear segmented progress, ring progress | Metric card, legend, bar/line charts, chart axes, accessible descriptions |
| Media | Avatar with fallback | Image loading/failure, photo and recording control layouts |
| Composition | Generic slots support app composition | Calendar, schedule, grid, table, reorder controls, plan comparisons, price timelines |
| Platforms | Phone-size actual Flutter widget rendering | Native iOS/Android, tablet/desktop responsive, watch-sized controls |

The first milestone has behavioral regression tests for palette contrast, button action/loading, selection, progress, scaled dark text, search clear, typed segments, numeric bounds, bottom navigation, ring progress, and the integrated diary. It does not claim every component state or platform is verified. Component-level state matrices, RTL checks and compact-width/large-text tests remain ongoing, alongside device builds and consumer integration.
