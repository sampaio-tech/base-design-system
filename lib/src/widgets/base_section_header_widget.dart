import 'package:flutter/widgets.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseSectionHeaderWidget extends StatelessWidget {
  const BaseSectionHeaderWidget({
    super.key,
    required this.title,
    this.trailing,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: BaseTextWidget(title, role: BaseTextRole.headingMedium),
            ),
            if (subtitle != null)
              BaseTextWidget(
                subtitle!,
                role: BaseTextRole.paragraphSmall,
                tone: BaseTextTone.secondary,
              ),
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ],
  );
}
