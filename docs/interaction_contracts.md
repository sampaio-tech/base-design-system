# Interaction contracts

Components deliver callbacks or native state transitions. Product-specific actions remain with callers. An interaction is applicable only when its control meaning calls for it; inert decoration and text do not receive artificial gestures. Explicit long-press or drag actions belong to contextual controls and reorderable content rather than ordinary button activation.

Legend: V = covered by automated regression; I = implemented through native control or package logic but dedicated regression pending; P = planned or incomplete; — = not applicable.

| Component | Tap/selection | Press/release/cancel feedback | Long press/hold | Keyboard/focus | Disabled/loading | Drag/swipe | Effects/animation | Semantics | Text scale | RTL |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Button | V | V | V (optional) | V | V | — | I | V | P | P |
| Tab button / tabs | V | I | — | I | V | V | I | I | V | V |
| Slider | V | I | — | I | V | I | I | I | P | P |
| Segmented control | V | I | — | I | I | — | I | I | P | P |
| Selection | V | I | — | I | I | — | I | I | P | P |
| Card | I | I | P | I | — | — | I | I | P | P |
| List item | I | I | P | I | — | — | I | I | V | V |
| Chip | I | I | — | I | I | — | I | I | P | P |
| Navigation header | Slot | Slot | — | Slot | Slot | — | — | I | V | V |
| Bottom navigation | V | I | — | I | — | — | I | I | P | P |
| Action dock | Slot | Slot | — | Slot | Slot | — | — | — | P | P |
| Search field | V | I | I | I | P | Native | I | I | P | P |
| Text field | I | I | I | I | I | Native | I | V | P | P |
| Stepper | V | I | P | I | I | — | I | I | P | P |
| Snackbar | V | I | — | I | — | Host | Host | I | V | V |
| Dialog | V | I | — | Host | — | — | Host | I | P | P |
| Sheet | I | I | — | Host | — | Host | Host | I | P | P |
| Banner | Slot | Slot | — | Slot | Slot | — | — | I | P | P |
| Avatar | — | — | — | — | — | — | — | I | P | P |
| Badge | — | — | — | — | — | — | — | I | P | P |
| Text | — | — | Native | — | — | Native | — | I | V | P |
| Section header | Slot | Slot | — | Slot | Slot | — | — | I | P | P |
| Segmented progress | — | — | — | — | — | — | — | I | P | P |
| Ring progress | — | — | — | — | — | — | I | I | P | P |
| Empty state | Slot | Slot | — | Slot | Slot | — | — | I | P | P |
| Skeleton | — | — | — | — | — | — | Static by design | Excluded | — | — |
| Icon / illustration | — | — | — | — | — | — | — | V | — | I |
| Option card | V | I | — | I | I | — | I | I | P | P |
| Media option | V | I | — | I | I | — | I | I | P | P |
| Step indicator | — | — | — | — | — | — | — | I | P | P |
| Date wheel | I | Native | — | Native | — | I | Native | Native | P | P |
| Wizard | Slot | Slot | Slot | Slot | Slot | Native scroll | Host | I | P | P |

Host = behavior supplied by the Flutter route or ScaffoldMessenger used by the caller. Slot = caller provides a widget with its own interaction contract. Native = text selection/editing behavior from Flutter, not simulated by the library.

## Remaining interaction patterns

- Contextual menu, list/card long press with explicit accessibility action, and reorderable content by dragging and accessible alternative controls.
- Button pressed-state cancellation and release regression, keyboard focus and activation across every interactive family.
- Slider drag and native text-field editing; swipe dismissal and bottom-sheet host behavior.
- Motion variants for interactions that benefit from animation, respecting reduced motion; static decorations remain static.
- Comprehensive behavior, visual state, touch target, contrast, text scale and RTL matrix for each eligible control at phone, tablet and watch sizes.

The verified labels in this matrix correspond to the narrowly described regression tests, not full accessibility or platform certification. The matrix is a continuous improvement checklist, not a claim of completion.
