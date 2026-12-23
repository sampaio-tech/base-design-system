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
  Widget build(BuildContext context) => Row(
    children: [
      if (leading != null) ...[leading!, const SizedBox(width: 8)],
      Expanded(
        child: Semantics(
          header: true,
          child: BaseTextWidget(title, role: BaseTextRole.headingMedium),
        ),
      ),
      if (actions.isNotEmpty) ...[
        const SizedBox(width: 8),
        Wrap(spacing: 8, children: actions),
      ],
    ],
  );
}
