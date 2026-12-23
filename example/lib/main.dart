import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import 'nutrition_diary_widget.dart';
import 'showcase_widget.dart';
import 'showcase/showcase_route_index_widget.dart';

void main() => runApp(const ExampleApplicationWidget());

final class ExampleApplicationWidget extends StatefulWidget {
  const ExampleApplicationWidget({
    super.key,
    this.initialBrightness = Brightness.light,
    this.showCatalog = false,
    this.showExamples = false,
  });
  final Brightness initialBrightness;
  final bool showCatalog;
  final bool showExamples;

  @override
  State<ExampleApplicationWidget> createState() =>
      _ExampleApplicationWidgetState();
}

final class _ExampleApplicationWidgetState
    extends State<ExampleApplicationWidget> {
  late Brightness _brightness = widget.initialBrightness;
  late bool _showCatalog = widget.showCatalog;
  late bool _showExamples = widget.showExamples;

  @override
  Widget build(BuildContext context) {
    final BaseThemeData theme = _brightness == Brightness.light
        ? const BaseLightThemeData(
            typography: BaseTypography(fontFamily: 'Inter'),
          )
        : const BaseDarkThemeData(
            typography: BaseTypography(fontFamily: 'Inter'),
          );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme.toMaterialTheme(),
      home: BaseAnimatedThemeWidget(
        data: theme,
        child: _showExamples
            ? ShowcaseRouteIndexWidget(
                onBack: () => setState(() {
                  _showExamples = false;
                  _showCatalog = true;
                }),
              )
            : _showCatalog
            ? ShowcaseWidget(
                onThemeChanged: _toggleTheme,
                onExamplesPressed: () => setState(() => _showExamples = true),
                onDiaryPressed: () => setState(() => _showCatalog = false),
              )
            : NutritionDiaryWidget(
                onCatalogPressed: () => setState(() => _showCatalog = true),
              ),
      ),
    );
  }

  void _toggleTheme() => setState(
    () => _brightness = _brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light,
  );
}
