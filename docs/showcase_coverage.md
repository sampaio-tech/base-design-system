# Showcase route coverage

The flow gallery has 259 destinations in 15 groups. The component catalog still has its separate 30 synthetic routes. Those routes and the standalone sample diary are excluded from the gallery count.

| Study family | Gallery destinations | Historical target |
| --- | ---: | ---: |
| Nutrition onboarding across four concepts | 48 | 48 |
| Nutrition memberships across four concepts | 12 | 12 |
| Recipe collection | 27 | 27 |
| Recipe collection, alternate | 27 | 27 |
| Health dashboard | 6 | 18 |
| Health dashboard with icons | 6 | 18 |
| Nutrition brand variants | 0 | 7 |
| Income journal | 24 | 24 |
| Fitness plan | 24 | 24 |
| Fitness community | 21 | 21 |
| Fitness logging | 21 | 21 |
| Interval timer and watch previews | 33 | 33 |
| Historical scope | 249 | 280 |
| Additional food diary | 10 | — |
| Current gallery | 259 | — |

The two health groups add six destinations to the previous 253. Each group maps screen/0 to Home, screen/1 to Daily intake and screen/2 to Quick actions over Home. The next three entries are screen/3 My favorites, screen/4 Manual entry and screen/5 Meal review. The prefixes are health and healthIcons. Search results are numbered from one. Changing presentation inside the gallery retains the current date and session journal. Reset restores sample entries. Camera, voice and reporting actions describe the limits of this local example.

A destination may be a sheet, a seeded state or an alternate presentation of a shared feature. Counting both themes for the 247 phone destinations plus 12 single-theme watch previews yields 506 expected visual samples. These counts describe navigation coverage only. They do not establish visual parity, native watch support or connected services. There are 31 historical presentations without a dedicated entry.

The original 482 phone and watch samples retain their existing capture suites. The 24 health samples are exercised by example/test/health_flow_test.dart with MOTION_CAPTURE pointing to a separate existing output directory. Capture at 390 × 844 logical pixels with 47 and 34 pixel top and bottom insets. Operating system bars are outside widget renders.

The one-sheet shortcut still saves a full serving. Browse and adjust portions opens a draft for the selected meal and day. Only Save meal changes the journal and favorites. Manual entry starts with a separate sample yogurt (20/12/4 g). The seeded food keeps its original values (15/12/2 g). Three reference foods require macro input because their source only supplies energy. Direct review opens an unsaved sample. The optional CAMERA_PHOTO provider supplies the pancake image. For widget comparisons, HEALTH_PHOTO can point to an authorized local image outside the repository. Without one the example displays an explicit unavailable state.
