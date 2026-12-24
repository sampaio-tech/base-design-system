import 'package:base_design_system_example/main.dart';
import 'package:base_design_system_example/journey/journey_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('identity exposes a single step and a live validation message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ExampleApplicationWidget(locale: Locale('pt'), journey: Username()),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('3 de 12'), findsOneWidget);
    final field = find.byType(TextField);
    final editable = find.byType(EditableText);
    final input = tester.getSemantics(editable);
    expect(input.flagsCollection.isTextField, isTrue);
    expect(input.label, contains('Nome de usuário'));
    expect(input.value, '@lucas.silva');
    await tester.enterText(field, 'nome..duplo');
    await tester.pumpAndSettle();
    final error = tester.getSemantics(
      find.text('Use letras e números. Separe as partes com um ponto.'),
    );
    expect(error.flagsCollection.isLiveRegion, isTrue);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(field, 'nome.duplo');
    await tester.pumpAndSettle();
    final success = tester.getSemantics(
      find.text('Nome de usuário disponível.'),
    );
    expect(success.flagsCollection.isLiveRegion, isTrue);
    expect(tester.getSemantics(editable).value, 'nome.duplo');
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });
}
