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
