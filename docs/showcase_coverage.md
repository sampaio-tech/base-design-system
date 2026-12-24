# Showcase route coverage

The flow gallery has 290 destinations in 16 groups. The component catalog still has its separate 30 synthetic routes. Those routes and the standalone sample diary are excluded from the gallery count.

| Study family | Gallery destinations | Historical target |
| --- | ---: | ---: |
| Nutrition onboarding across four concepts | 48 | 48 |
| Nutrition memberships across four concepts | 12 | 12 |
| Recipe collection | 27 | 27 |
| Recipe collection, alternate | 27 | 27 |
| Health dashboard | 18 | 18 |
| Health dashboard with icons | 18 | 18 |
| Nutrition brand variants | 7 | 7 |
| Income journal | 24 | 24 |
| Fitness plan | 24 | 24 |
| Fitness community | 21 | 21 |
| Fitness logging | 21 | 21 |
| Interval timer and watch previews | 33 | 33 |
| Historical scope | 280 | 280 |
| Additional food diary | 10 | — |
| Current gallery | 290 | — |

The Coral group appends seven destinations to the previous 283. Its screen/0 through screen/6 entries are Diary, Welcome, Goal, Preferences, Search, Portion and Daily summary. The two themes add 14 expected samples via example/test/coral_flow_test.dart using MOTION_CAPTURE. The gallery shares a local Coral session until reset. Food and onboarding data are separate from the other sample families. The illustrative day has 1,130 kcal including a 570 kcal lunch. The two paired meals only supply combined macros. If the combinations change, unknown nutrients are marked incomplete. A 170 g cup of yogurt has 150 kcal and 18, 15 and 2 g of carbohydrate, protein and fat respectively.

The two health groups have 18 destinations each. Each group maps screen/0 to Home, screen/1 to Daily intake and screen/2 to Quick actions over Home. The next three entries are screen/3 My favorites, screen/4 Manual entry and screen/5 Meal review. The prefixes are health and healthIcons. Search results are numbered from one. Changing presentation inside the gallery retains the current date and session journal. Reset restores sample entries. Camera and voice actions describe the limits of this local example.

A destination may be a sheet, a seeded state or an alternate presentation of a shared feature. Counting both themes for the 278 phone destinations plus 12 single-theme watch previews yields 568 expected visual samples. These counts describe navigation coverage only. They do not establish visual parity, native watch support or connected services. All 280 historical presentations have a navigation entry. Visual review, interaction testing and native acceptance remain separate requirements.

The original 482 phone and watch samples retain their existing capture suites. The 72 health samples are exercised by example/test/health_flow_test.dart with MOTION_CAPTURE pointing to a separate existing output directory. Capture at 390 × 844 logical pixels with 47 and 34 pixel top and bottom insets. Operating system bars are outside widget renders.

The two health groups each add screen/6 Weekly overview, screen/7 Calories and screen/8 Macronutrients. The report icon and the existing report row both open the Monday through Sunday week containing the selected diary date. Week arrows and chart selections change the date without adding entries. Only logged days contribute to averages and the illustrative goal comparison. Energy shares use 4, 4 and 9 kcal per gram normalized by their sum. Reported calories come from the saved entries independently. No entries means no average. The report row uses Selected week for the same Monday through Sunday period.

Both health presentations add screen/9 Workout library, screen/10 Medals and screen/11 Weekly challenge. Training and Medals on Home now open these routes. The challenge starts on the sample week of June 2–8, 2025, with five active dates. Its selected date is independent of the food diary. Opening a workout or cancelling its sheet never logs activity. Confirmation credits at most one day per local date. Completing seven distinct days unlocks the weekly medal once, retained when browsing another week. The six original medals and June distance are illustrative. No sensor access, distance estimation or persistence is involved.

Both presentations add screen/12 Camera preview, screen/13 Example analysis and screen/14 Text entry. The optional local image is displayed only. Missing and failed images allow manual entry or the labeled sample. The sample is one food with a 180 g serving. The 140 g and 40 g rows explain its composition and are never additional entries. Text only initializes a name and leaves every numeric field blank. The Voice option explains the local limitation and returns to the editable description. No hardware, recognition or network service is used. Returning to the description restores the typed text. Cancel discards the draft. Both paths reuse screen/4 and screen/5 before one explicit save.

The one-sheet shortcut still saves a full serving. Browse and adjust portions opens a draft for the selected meal and day. Only Save meal changes the journal and favorites. Manual entry starts with a separate sample yogurt (20/12/4 g). The seeded food keeps its original values (15/12/2 g). Three reference foods require macro input because their source only supplies energy. Direct review opens an unsaved sample. The optional CAMERA_PHOTO provider supplies the pancake image. For widget comparisons, HEALTH_PHOTO can point to an authorized local image outside the repository. Without one the example displays an explicit unavailable state.

Both presentations add screen/15 Energy, screen/16 Heart health and screen/17 Voice. Energy is available from Home and links to Heart health and the existing workout library. Both sample pages share the diary date. Only the demo day has fictional readings. The weekly strip places that sample on its actual weekday and uses a dash for missing data. No food or workout entry changes a reading. The activity challenge retains its own date.

Voice opens directly over Daily intake or from the Text or voice shortcut via the Voice tab. It has no audio input. Returning to Text preserves a typed description. The manual form starts with blank quantities and nutrients. Only the existing review action can confirm this draft.
