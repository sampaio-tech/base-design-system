# Nutrition journeys

The example starts in the MacroSecret welcome flow. It follows the platform language and initial brightness. English is the default locale and Portuguese is available. The other flows use compile-time options.

```sh
flutter run -t lib/main.dart
flutter run -t lib/main.dart --dart-define=CONCEPT=fitness
flutter run -t lib/main.dart --dart-define=CONCEPT=camera
flutter run -t lib/main.dart --dart-define=CONCEPT=menu
flutter run -t lib/main.dart --dart-define=PREMIUM=true
```

Combine PREMIUM with CONCEPT to open the corresponding benefits, comparison and trial flow. Controls are local examples. No payment, account, camera, voice service, notification or network integration is included. Finishing setup displays a subscription demonstration. The older diary remains reachable by leaving the example flow.

## Type

Inter ships with its license. A private build with permission to use the complete typefaces can place UberMove-Bold.ttf and UberMoveText-Regular.ttf, UberMoveText-Medium.ttf and UberMoveText-Bold.ttf under assets/fonts before building. The build bundles this directory. Never distribute a build containing those files without permission. Keep the files outside version control. Missing faces fall back to Inter. PDF subsets do not provide a complete typeface.

## Verification

Run flutter test in the package and in the example. The journey capture tests are opt-in. Set JOURNEY_CAPTURE to an existing private output directory, and JOURNEY_GROUP to O for onboarding or P for paywalls. Run each group separately with flutter test test/journey_test.dart. For direct font measurements, the harness accepts authorized private font files with the group letter prefixed to each filename in the output directory. It writes rendered PNGs and text geometry. Captures use a 390 by 844 logical viewport. Flutter tests simulate keyboard insets and do not include the device keyboard, status or home bars.

## Example content

Names, usernames, amounts, plans and profile entries are illustrative placeholders for local interaction testing. Illustrations and icons stand in for unavailable artwork. No reference documents, private photographs or proprietary font files are included. Inter is distributed under the SIL Open Font License in assets/fonts/OFL.txt.

## Camera photograph

The default camera demo needs no photograph or extra manifest entry. To supply your own image, pass an ImageProvider to the camera concept. The same provider supplies welcome, review and benefits. For example, an app using FlutterGen can pass `Camera(photograph: Assets.photos.meal.provider())` to ExampleApplicationWidget. A MemoryImage also works. Use a square image with the subject near the center because the three frames use different cover crops.

To use a bundled asset in the example, add a licensed file under the example directory and declare its path under `flutter.assets` in the example pubspec. For a file at `assets/photos/meal.jpg`, restart with the following command.

```sh
flutter run -t lib/main.dart --dart-define=CONCEPT=camera --dart-define=CAMERA_PHOTO=assets/photos/meal.jpg
```

An omitted provider keeps the demo illustration. A pending or failed provider shows a neutral placeholder. For local capture tests, set JOURNEY_PHOTO to an absolute path to a readable photograph outside the repository. This test-only option requires no asset declaration. Keep private images and resulting captures out of version control.

## Flow browser

Run these commands from the example folder with a booted iOS simulator. Replace DEVICE_ID with the identifier from Flutter devices.

```sh
flutter pub get
flutter devices
flutter run -d DEVICE_ID -t lib/main.dart --dart-define=FLOWS=true --dart-define=PORTUGUESE=true
```

Omit PORTUGUESE to follow the device locale. The existing screen examples index also has a Flows button. Each group offers onboarding and subscription shortcuts. Expand All screens to enter an individual step. The bottom toolbar returns to the index, resets the current entry or changes the theme. Theme changes preserve input. Reset discards changes and reopens the originally selected step. The standard back action follows the journey. The toolbar is exclusive to the browser and reduces the available height. Use the direct launch commands above for full-height visual checks.

Run `flutter test test/journey_index_test.dart` to exercise both shortcuts and all 15 steps in each of the four current groups. Register future groups when their interactive screens are ready.

## Gym WP plan setup

The Flows index includes Gym WP with 24 direct entries from welcome to the annual offer. Launch the standalone setup from the example directory with `flutter run --dart-define=GYM=true --dart-define=PORTUGUESE=true`. Omit PORTUGUESE to use the device locale. The example supports light and dark themes.

The summary reflects the selected goal, equipment, priority areas, cardio, training days and duration. Exercise details and the suggested split are illustrative. Tap a scheduled day to change its day and time. The pencil reopens setup with existing answers. Saving reminders returns to the summary with those selections in memory. Leaving the flow discards them. Sign-in and health connections show local explanations. No account, notification or health services are used.

For authorized photography, pass a GymPhotos record with welcome and plan image providers to ExampleApplicationWidget. Bundled assets must be declared in the example pubspec and can be selected with GYM_WELCOME and GYM_PLAN Dart defines. No image is required. Without one, each slot shows a neutral placeholder. For local widget captures, set GYM_CAPTURE to an existing private directory and GYM_WELCOME and GYM_PLAN environment variables to local image file paths before running `flutter test test/gym_capture_test.dart`. Keep photos, captures and reference documents outside the repository.

The My plan shortcut opens the workout dashboard. Start a workout, select an exercise, edit its load or repetitions and finish a set to start the rest timer. Programs supports search and filters. Program descriptions use local dialogs. The fatigue chart links to muscle details. Progress opens body measurements. Profile edits the goal, duration, experience and schedule. Exercise changes are stored per day and exercise in the current session. Review a workout from its day after checking a set. A direct summary shows the fictional sample totals from the design. A workout you edit uses the checked sets to calculate repetitions and volume. The weekly chart, profile, muscle estimates and historical measurements are illustrative. A saved workout updates the local count. No health data is read. Leaving or resetting the flow clears the demo.

Select Gym WP Pro under Profile, then tap the banner or star to compare plans. Selecting a billing period updates the disclosure and button. Closing the comparison presents a sample annual offer. Continue free returns to the preceding screen. Subscription, restore and legal actions show local explanations. They never contact a store or charge a customer.

For the six workout screens, use WorkoutPhotos through ExampleApplicationWidget or supply local asset paths with GYM_WELCOME (squat), GYM_PLAN (bench), GYM_PULL_UP, GYM_DEADLIFT, GYM_ROW, GYM_CURL, GYM_PULLDOWN, GYM_HOME and GYM_RUNNING. The capture test accepts a GYM_MEDIA directory containing optional squat.jpg, bench.jpg, pullUp.jpg, deadlift.jpg, row.jpg, curl.jpg, pulldown.jpg, home.jpg and running.jpg. Keep authorized assets and manifest changes private.

## Prepare a temporary iOS example host

The example has no checked-in iOS Runner. On a Mac with Xcode and the Flutter toolchain installed, start in a disposable copy of the repository root. Check available disk space and keep at least 8 GiB free. Choose an installed simulator. Skip host generation if the copy already contains an iOS project.

```sh
df -h .
xcrun simctl list devices available
if [ ! -e example/ios ]; then
  temporary=$(mktemp -d)
  flutter create --no-pub --platforms=ios --project-name base_design_system_example --org tech.sampaio "$temporary/host" &&
    cp -R "$temporary/host/ios" example/ios
fi
test -f example/ios/Runner.xcodeproj/project.pbxproj || exit 1
cd example
flutter pub get
open -a Simulator
flutter devices
flutter run -d DEVICE_ID -t lib/main.dart --dart-define=FLOWS=true --dart-define=PORTUGUESE=true
```

Replace DEVICE_ID with the running simulator identifier. For private visual checks, declare authorized photos in the local example asset list and append the corresponding Dart defines, including CAMERA_PHOTO where needed. Verify launch, screen selection, reset, theme, keyboard and system insets on the simulator. A Flutter bundle alone does not verify native startup.

## Hevy

Run `flutter run -t lib/main.dart --dart-define=HEVY=true --dart-define=PORTUGUESE=true` in the example or use the Hevy group under Flows. The group offers shortcuts to onboarding, set logging, the feed, training, profile and plans. All screens lists 21 entries. Completion of onboarding opens the feed. Use the profile settings to open membership questions and compare plans.

Use sample inputs only. The email form validates the format of the sample address, password length and username locally. The availability message is illustrative. Sign-in options open explanations. No account or health service is contacted. Changes last until the flow is reset or closed. The health step supports three independent choices and a skip action. The working sets table supports editing, adding and marking sets. The selected unit and highest completed load are reflected in the progress view. Earlier data points are illustrative.

Optional authorized assets can be supplied through HevyPhotos or the HEVY_WELCOME, HEVY_BENCH, HEVY_ROW, HEVY_RUNNING, HEVY_STRENGTH, HEVY_HOME, HEVY_CURL and HEVY_PROVIDER_ICON asset paths in a private example manifest. Without these, the public example uses neutral placeholders. For private comparisons, set HEVY_CAPTURE to an existing directory and set HEVY_WELCOME, HEVY_BENCH and HEVY_PROVIDER_ICON to local files. Set HEVY_MEDIA to the private directory containing row.jpg, running.jpg, strength.jpg, home.jpg and curl.jpg before running `flutter test test/hevy_capture_test.dart`. Keep files outside the checkout.

Comments, follows, workout saves, visibility, measurements and membership choices use in-memory demo data. No payment, camera, remote post or store action occurs. The rest timer is silent. Direct entries show independent sample data, including the example volume on Finish. Starting a routine uses unchecked sets and calculates the volume from the sets you complete. Open Calendar from Profile to inspect local saves. Reset or leave the demo to discard changes.

## Strong

Use the Strong group under Flows or run `flutter run -t lib/main.dart --dart-define=STRONG=true --dart-define=PORTUGUESE=true`. The index opens each of 21 sample states directly. For the complete gallery use `--dart-define=FLOWS=true` instead of selecting one family.

Start an empty workout to see the selection tutorial. Three example exercises are initially selected. Search or filter, adjust the selection, then start the routine. Completing a set opens rest if another set remains. Finish and save to see the actual completed volume in History. Warm-up sets are excluded. Direct Finish and History entries show independent example totals. The calendar lists locally saved sessions. Use the tools button on Train for warm-up, plates, estimated maximum or plan benefits. The plate example assumes a 20 kg bar and even loads from 20 to 300 kg. The premium banner or star opens comparison. Subscription review is illustrative.

For private testing only, inject StrongPhotos or supply authorized private asset paths using STRONG_DEADLIFT, STRONG_BENCH, STRONG_ROW, STRONG_CURL, STRONG_SQUAT, STRONG_PULL, STRONG_PULLDOWN, STRONG_GOOGLE and STRONG_FACEBOOK. Keep those files out of version control. The public build uses placeholders. For `flutter test test/strong_capture_test.dart`, set STRONG_CAPTURE to an existing output directory and optionally set STRONG_MEDIA to a private folder containing deadlift.jpg, bench.jpg, row.jpg, curl.jpg, squat.jpg, pull.jpg, pulldown.jpg, google.png and facebook.png.

The demo uses local state, a silent countdown and example data. Sign-in, health access and payments are explanatory only. Closing or resetting the flow discards changes.

## ServerLife

Open ServerLife from Flows or run `flutter run -t lib/main.dart --dart-define=SERVER_LIFE=true --dart-define=PORTUGUESE=true`. All 24 entries support both themes. The demo uses sample earnings in Brazilian reais, starting on June 14, 2026. Changes are kept in memory. No real account, notification, payroll or store service is connected.

Select a date and log a shift. Tap the start or end time to edit it. Select cash, card or tip-out before entering amounts. The first digit replaces the current value. Review and save to update the calendar. Open an existing shift to edit it. Tap the calendar summary for the shift list. The Totals chart opens weekday averages. Use the filter icon to reach comparisons and payroll. Forecast uses the sample average and an adjustable remaining shift count. The simulation adds planned dates without increasing received earnings. More opens job settings, schedule, payments, reminders and plan review.

The public build uses generic sign-in icons. For authorized private assets, inject ServerPhotos or set SERVER_GOOGLE and SERVER_FACEBOOK to local asset paths declared in a private manifest. For `flutter test test/server_capture_test.dart` use SERVER_CAPTURE for an existing output directory and optionally SERVER_MEDIA for a private directory containing google.png and facebook.png.

## Interval Timer

Run `flutter run -t lib/main.dart --dart-define=FLOWS=true --dart-define=PORTUGUESE=true` and open the Interval Timer phone or Watch preview group. Use the screen index for all 21 phone and 12 watch-sized entries. The Watch group is a Flutter preview at 316 × 376. No native watchOS target is installed.

Select a routine or use + to create one. Tap the name, rounds, cycles or a phase to edit it. During a workout, use the sliders icon to reset, change colors or end. Save a completed workout to the sample week in June 2026. Tap a logged workout and edit its label, or long-press the history row to remove it. Open the weekly chart and its toolbar button to preview home widgets. Tap the Pro banner to compare plans.

In the Watch preview, tap the running face to pause, then tap again to open controls. Long-press the face to go straight to controls. Tap the completed ring for the time breakdown and a row for the weekly report.

All records and preferences live in memory. Heart rates and connections are illustrative. The foreground demo stays silent and never requests device permissions, starts background services, shares externally or makes purchases. Set INTERVAL_CAPTURE to an existing folder when running `flutter test test/interval_capture_test.dart` to export 54 captures and text measurements.

## ReciMe v2

Run `flutter run -t lib/main.dart --dart-define=FLOWS=true --dart-define=PORTUGUESE=true` and choose ReciMe v2. The index includes 27 stages with both themes. Back, theme and reset are available from the gallery.

Choose a first dish and its book. Tap the books heading to switch to all recipes. Tap a book cover inside the open book to rename it. The search field matches local names and ingredients. Use + to preview imports. Links are validated locally and never fetched. Link and text previews use an illustrative pasta recipe. Editing an imported title makes a separate local copy when saved. Camera, account, sharing and subscription controls only demonstrate local UI. Counts on the book covers are illustrative. The public demo includes a small subset of dishes.

Tap a recipe title to edit it or its serving caption to scale the ingredients. The step timer works while the cooking view is open. Recipes, quantities, steps and timings are illustrative UI data. In the weekly planner, tap a meal chevron to replace or clear a meal. Generate opens the ingredient picker for the last scheduled meal on that day. Adding the selected items replaces the current sample shopping list. All changes are in memory.

The example runs without photography. Inject `KitchenPhotos` or use `KITCHEN_MEDIA` as a Dart define pointing to an asset folder declared in a local manifest. Use only authorized JPEGs named pasta, pancakes, chicken, salmon, mushrooms, salad, pizza, toast and rice with the .jpg extension. For widget captures set the environment variable KITCHEN_CAPTURE to an existing output folder and optionally KITCHEN_MEDIA to a local folder with those nine files. Run `flutter test test/kitchen_capture_test.dart`. Keep private media outside version control.

## ReciMe original edition

Choose ReciMe or ReciMe v2 separately under Flows. Both editions share the same local recipe engine and optional photo providers. The original uses a taller video card, a three-provider sign-in screen with guest access, a segmented share sheet and an elevated add glyph. The capture test exports 54 original and 54 revised panels.

## Journey navigation and motion

This increment covers the four onboarding concepts and their paywalls. The gallery opens the journey on a Cupertino route. BaseFlowWidget keeps prior steps mounted for interactive returns. Only the current step should process input. The route stack uses an ordered list of stable step identities. Remove the active step in onBack after a completed pop. Use delegateFirstBack when the outer route should handle the first page. Direct links without a previous route use the explicit back action.

BaseScaffoldWidget gives the header and footer independent space inside safe insets. Pass non-scrolling body content. The body owns its scroll controller and dismisses the keyboard on drag. Oversized bars can scroll locally to leave content reachable. The gallery utility bar hides while editing with the software keyboard. BaseAdaptiveSheetWidget presents a draggable Cupertino sheet on iOS and a Material bottom sheet elsewhere. Reduced motion uses instant routes and a bottom sheet without entrance animation. BasePressButtonWidget and BaseSelectionMotionWidget use the short Base timing token.

The public sampaio-tech/iOS-design-system source at 10dd6be22f4ca9b3b3348664477e2ae8b03da3a7 informed the structure. Its lib/src/widgets/scaffold_widget.dart uses separate navigation and toolbar slots, conditional body extension for filtered bars, system overlay styling and focus dismissal. cupertino_navigation_bar_widget.dart wraps CupertinoNavigationBar. button_widget.dart and cupertino_button_widget.dart coordinate opacity, press and hold. cupertino_sheet_widget.dart provides drag-enabled Cupertino sheets. Base retains opaque bars and its semantic color system.

Run the gallery test from the example directory with the same defines used on the simulator.

```sh
flutter test --dart-define=FLOWS=true --dart-define=PORTUGUESE=true test/journey_motion_test.dart
```

Set MOTION_CAPTURE to an existing private directory to record intermediate frames. The tests use Flutter's iOS target override, an Inter fallback, and simulated logical insets. Validate native status bars, touch response, keyboard placement and gesture arbitration again in the iOS runner.
