import 'package:flutter/widgets.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseNavigationHeaderWidget extends StatelessWidget {
  const BaseNavigationHeaderWidget({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final titleContent = Semantics(
        header: true,
        child: BaseTextWidget(title, role: BaseTextRole.headingMedium),
      );
      final actionsContent = Wrap(spacing: 8, runSpacing: 8, children: actions);
      if (actions.isNotEmpty &&
          (constraints.maxWidth < 300 ||
              MediaQuery.textScalerOf(context).scale(16) > 26)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 8)],
                Expanded(child: titleContent),
              ],
            ),
            const SizedBox(height: 8),
            actionsContent,
          ],
        );
      }
      return Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(child: titleContent),
          if (actions.isNotEmpty) ...[const SizedBox(width: 8), actionsContent],
        ],
      );
    },
  );
}
