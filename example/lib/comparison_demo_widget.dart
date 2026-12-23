import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ComparisonDemoWidget()));

final class ComparisonDemoWidget extends StatefulWidget {
  const ComparisonDemoWidget({super.key});
  @override
  State<ComparisonDemoWidget> createState() => _ComparisonDemoWidgetState();
}

final class _ComparisonDemoWidgetState extends State<ComparisonDemoWidget> {
  String selected = 'individual';
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: BaseLargeSpacing.all,
        children: [
          BasePlanSelectorWidget<String>(
            selected: selected,
            onChanged: (value) => setState(() => selected = value),
            first: const BasePlanChoice(
              value: 'individual',
              title: Text('Individual'),
              amount: Text('One seat'),
              detail: Text('Personal workspace'),
            ),
            second: const BasePlanChoice(
              value: 'team',
              title: Text('Team'),
              amount: Text('Five seats'),
              detail: Text('Shared workspace'),
            ),
          ),
          const SizedBox(height: BaseExtraLargeSpacing.points),
          const BaseComparisonWidget(
            heading: BaseComparisonHeading(
              label: Text('Tools'),
              first: Text('Solo'),
              second: Text('Team'),
            ),
            features: [
              BaseComparisonFeature(
                label: Text('Notes'),
                first: Icon(Icons.check),
                second: Icon(Icons.check),
                semanticLabel: 'Notes in both workspaces',
              ),
              BaseComparisonFeature(
                label: Text('Roles'),
                first: Icon(Icons.remove),
                second: Icon(Icons.check),
                semanticLabel: 'Roles in team workspaces only',
              ),
            ],
          ),
          const SizedBox(height: BaseExtraLargeSpacing.points),
          BaseTimelineWidget(
            steps: [
              const BaseTimelineStep(
                marker: Icon(Icons.folder_outlined),
                title: Text('Set up'),
                description: Text('Create a workspace.'),
              ),
              BaseTimelineStep(
                marker: const Icon(Icons.edit_outlined),
                title: const Text('First project'),
                description: Text(
                  selected == 'team'
                      ? 'Invite collaborators.'
                      : 'Write your first note.',
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
