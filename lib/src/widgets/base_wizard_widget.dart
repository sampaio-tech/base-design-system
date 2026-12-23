import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_action_dock_widget.dart';
import 'base_button_widget.dart';
import 'base_icon_widget.dart';
import 'base_navigation_header_widget.dart';
import 'base_text_widget.dart';

final class BaseWizardWidget extends StatelessWidget {
  const BaseWizardWidget({
    super.key,
    required this.header,
    required this.title,
    required this.body,
    required this.actions,
    required this.backLabel,
    this.description,
    this.onBack,
    this.progress,
    this.bodyBeforeTitle = false,
  });

  final String header;
  final String title;
  final String? description;
  final Widget body;
  final List<Widget> actions;
  final String backLabel;
  final VoidCallback? onBack;
  final Widget? progress;
  final bool bodyBeforeTitle;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BaseNavigationHeaderWidget(
                  title: header,
                  leading: onBack == null
                      ? null
                      : BaseButtonWidget.assetIcon(
                          icon: BaseIconData.back,
                          semanticLabel: backLabel,
                          kind: const BaseTertiaryButtonKind(),
                          size: const BaseCompactButtonSize(),
                          onPressed: onBack,
                        ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 12),
                  progress!,
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (bodyBeforeTitle) ...[body, const SizedBox(height: 24)],
                Semantics(
                  header: true,
                  child: BaseTextWidget(title, role: BaseTextRole.headingLarge),
                ),
                if (description != null) ...[
                  const SizedBox(height: 8),
                  BaseTextWidget(description!, tone: BaseTextTone.secondary),
                ],
                if (!bodyBeforeTitle) ...[const SizedBox(height: 24), body],
              ],
            ),
          ),
          if (actions.isNotEmpty) BaseActionDockWidget(actions: actions),
        ],
      ),
    ),
  );
}
