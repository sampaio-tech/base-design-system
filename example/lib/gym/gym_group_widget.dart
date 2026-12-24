import 'gym_stage.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../journey/copy.dart';
import 'gym_copy.dart';

final class GymGroupWidget extends StatelessWidget {
  const GymGroupWidget({super.key, required this.onOpen});
  final ValueChanged<int> onOpen;
  @override
  Widget build(BuildContext context) {
    final copy = GymCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BaseSectionHeaderWidget(title: 'Gym WP'),
        FilledButton.tonal(
          key: const ValueKey('gym/start'),
          onPressed: () => onOpen(const GymWelcome().position),
          child: Text(copy.start),
        ),
        FilledButton.tonal(
          key: const ValueKey('gym/training'),
          onPressed: () => onOpen(const GymHome().position),
          child: Text(copy.entries[const GymHome().position]),
        ),
        ExpansionTile(
          key: const PageStorageKey('gym'),
          tilePadding: EdgeInsets.zero,
          title: Text(JourneyCopy.of(context).screenIndex),
          children: [
            for (final (index, label) in copy.entries.indexed)
              ListTile(
                key: ValueKey('gym/screen/$index'),
                leading: Text('${index + 1}'),
                title: Text(label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(index),
              ),
          ],
        ),
      ],
    );
  }
}
