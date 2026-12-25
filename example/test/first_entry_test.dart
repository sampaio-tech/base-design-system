import 'package:base_design_system_example/journey/first_entry_widget.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:base_design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'journey_index_test.dart' show activate, openIndex;

Future<void> openBreakfast(
  WidgetTester tester, {
  int page = 11,
  bool compact = false,
  bool portuguese = false,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = compact
      ? const Size(320, 568)
      : const Size(390, 844);
  addTearDown(tester.view.reset);
  if (compact) {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.runAsync(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader(
      'RecipeAction',
    )..addFont(rootBundle.load('assets/fonts/Inter-18ptExtraBold.ttf'))).load();
  });
  await tester.pumpWidget(
    ExampleApplicationWidget(
      journey: Profile(page),
      initialBrightness: brightness,
      locale: Locale(portuguese ? 'pt' : 'en'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fillEntry(WidgetTester tester, int index, String text) async {
  final field = find.byType(TextField).at(index);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

FirstDiaryWidget diary(WidgetTester tester) =>
    tester.widget<FirstDiaryWidget>(find.byType(FirstDiaryWidget));

void main() {
  testWidgets('Gallery exploration and unsupported methods never log food', (
    tester,
  ) async {
    await openIndex(tester);
    await activate(
      tester,
      find.descendant(
        of: find.byKey(const PageStorageKey('MacroSecret')),
        matching: find.text('All screens'),
      ),
    );
    await activate(tester, find.byKey(const ValueKey('MacroSecret/screen/10')));
    final manual = find.text('Type a food');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Type a food')),
      isSemantics(
        isSelected: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    for (final method in ['Photograph your plate', 'Describe by voice']) {
      final option = find.text(method);
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel(method)),
        isSemantics(isChecked: false),
      );
      await activate(tester, option);
      expect(find.textContaining('No entry was created'), findsOneWidget);
      expect(find.textContaining('150 kcal'), findsNothing);
      await activate(
        tester,
        find.textContaining(RegExp(r'^cancel$', caseSensitive: false)),
      );
      await activate(tester, option);
      await activate(
        tester,
        find.descendant(
          of: find.byType(MethodNoticeWidget),
          matching: find.text('Type a food'),
        ),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty,
      );
      await activate(
        tester,
        find.textContaining(RegExp(r'^cancel$', caseSensitive: false)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Type a food')),
        isSemantics(isChecked: true),
      );
    }
    await activate(tester, find.text('Explore the diary first'));
    expect(diary(tester).session.journal.entries, isEmpty);
    expect(diary(tester).session.draft, isNull);
    expect(find.text('No entries'), findsOneWidget);
    await activate(tester, find.text('Back to entry'));
    await activate(tester, manual);
    await fillEntry(tester, 0, 'Apple');
    await fillEntry(tester, 1, '100');
    await activate(tester, find.text('Review entry'));
    expect(find.textContaining('Missing data'), findsOneWidget);
    expect(find.textContaining('150 kcal'), findsNothing);
    expect(find.text('Save and open diary'), findsNothing);
    await activate(
      tester,
      find.textContaining(RegExp(r'^cancel$', caseSensitive: false)),
    );
    await activate(tester, find.text('Explore the diary first'));
    expect(diary(tester).session.journal.entries, isEmpty);
  });

  testWidgets(
    'An explicit example scales once and remains local across Premium',
    (tester) async {
      await openBreakfast(
        tester,
        portuguese: true,
        brightness: Brightness.dark,
      );
      await activate(tester, find.text('Adicionar alimento'));
      await activate(tester, find.text('Usar exemplo de iogurte'));
      await fillEntry(tester, 1, '85,0');
      expect(find.text('75 kcal'), findsOneWidget);
      await activate(tester, find.text('Revisar registro'));
      expect(find.text('85 g · 75 kcal'), findsOneWidget);
      expect(find.textContaining('150 kcal'), findsNothing);
      await activate(tester, find.text('Iogurte grego'));
      await fillEntry(tester, 1, '170');
      await activate(
        tester,
        find.textContaining(RegExp(r'^cancelar$', caseSensitive: false)),
      );
      expect(find.text('85 g · 75 kcal'), findsOneWidget);
      final save = find.text('Salvar e abrir o diário');
      await tester.tap(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final session = diary(tester).session;
      final entry = session.journal.entries.single;
      expect(entry.amount, 85);
      expect(entry.value.calories, 75);
      expect(session.journal.total(session.day).grams, [10, 6, 1]);
      expect(find.text('Iogurte grego'), findsOneWidget);
      expect(find.text('75 kcal'), findsOneWidget);
      expect(find.text('MacroSecret Premium'), findsNothing);
      await activate(tester, find.text('Ver benefícios Premium'));
      expect(find.text('MacroSecret Premium'), findsOneWidget);
      await activate(tester, find.byType(IconButton).first);
      expect(diary(tester).session.journal.entries.single, same(entry));
      await activate(tester, find.byType(BackButton));
      await activate(tester, find.text('Abrir diário'));
      expect(diary(tester).session.journal.entries.single, same(entry));
    },
  );

  testWidgets('Direct review has no write and back preserves an empty diary', (
    tester,
  ) async {
    await openBreakfast(tester, page: 12);
    expect(find.text('170 g · 150 kcal'), findsOneWidget);
    await activate(tester, find.byType(BackButton));
    await activate(tester, find.text('Explore the diary first'));
    expect(diary(tester).session.journal.entries, isEmpty);
  });

  testWidgets('Changing a serving clears manual data and zero remains valid', (
    tester,
  ) async {
    await openBreakfast(tester);
    await activate(tester, find.text('Add food'));
    for (final (index, text) in ['Water', '100', '12', '1', '1', '1'].indexed) {
      await fillEntry(tester, index, text);
    }
    await fillEntry(tester, 1, '200');
    for (final field
        in tester.widgetList<TextField>(find.byType(TextField)).skip(2)) {
      expect(field.controller!.text, isEmpty);
    }
    for (var index = 2; index < 6; index++) {
      await fillEntry(tester, index, '0');
    }
    await activate(tester, find.text('Review entry'));
    await activate(tester, find.text('Save and open diary'));
    final entry = diary(tester).session.journal.entries.single;
    expect(entry.amount, 200);
    expect(entry.value.calories, 0);
    expect(entry.value.grams, [0, 0, 0]);
  });

  for (final brightness in Brightness.values) {
    for (final portuguese in [true, false]) {
      testWidgets(
        'Manual values with keyboard in compact $brightness pt=$portuguese',
        (tester) async {
          await openBreakfast(
            tester,
            compact: true,
            brightness: brightness,
            portuguese: portuguese,
          );
          await activate(
            tester,
            find.text(portuguese ? 'Adicionar alimento' : 'Add food'),
          );
          final review = find.text(
            portuguese ? 'Revisar registro' : 'Review entry',
          );
          await fillEntry(tester, 0, 'Sample');
          await fillEntry(tester, 1, '0');
          await activate(tester, review);
          expect(find.byType(BreakfastEditorWidget), findsOneWidget);
          await fillEntry(tester, 1, portuguese ? '45,5' : '45.5');
          await fillEntry(tester, 2, '42');
          await fillEntry(tester, 3, '0');
          await fillEntry(tester, 4, '2');
          await fillEntry(tester, 5, '-1');
          await activate(tester, review);
          expect(find.byType(BreakfastEditorWidget), findsOneWidget);
          tester.view.viewInsets = const FakeViewPadding(bottom: 210);
          await tester.pumpAndSettle();
          final header = tester.getTopLeft(find.byType(BackButton));
          final footer = tester.getTopLeft(review);
          await fillEntry(tester, 5, '1');
          expect(tester.getTopLeft(find.byType(BackButton)), header);
          expect(tester.getTopLeft(review), footer);
          expect(tester.getBottomRight(review).dy, lessThanOrEqualTo(358));
          expect(tester.testTextInput.isVisible, isTrue);
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText).last)
                .focusNode
                .hasFocus,
            isTrue,
          );
          await activate(tester, review);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(find.textContaining('150 kcal'), findsNothing);
          expect(find.textContaining('42 kcal'), findsOneWidget);
          await activate(
            tester,
            find.text(
              portuguese ? 'Salvar e abrir o diário' : 'Save and open diary',
            ),
          );
          final entry = diary(tester).session.journal.entries.single;
          expect(entry.food.name, 'Sample');
          expect(entry.amount, 45.5);
          expect(entry.value.calories, 42);
          expect(entry.value.grams, [0, 2, 1]);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
