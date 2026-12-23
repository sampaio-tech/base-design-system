import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_action_dock_widget.dart';
import 'base_button_widget.dart';
import 'base_icon_widget.dart';
import 'base_navigation_header_widget.dart';
import 'base_text_widget.dart';

@immutable
sealed class BaseWizardLayout {
  const BaseWizardLayout();
}

final class BaseStandardWizardLayout extends BaseWizardLayout {
  const BaseStandardWizardLayout();
}

final class BaseOnboardingWizardLayout extends BaseWizardLayout {
  const BaseOnboardingWizardLayout();
}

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
    this.layout = const BaseStandardWizardLayout(),
    this.section,
    this.footer,
    this.leadingBody,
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
  final BaseWizardLayout layout;
  final String? section;
  final Widget? footer;
  final Widget? leadingBody;

  @override
  Widget build(BuildContext context) {
    if (layout is BaseOnboardingWizardLayout) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Row(
                  children: [
                    if (onBack != null)
                      BaseButtonWidget.assetIcon(
                        icon: BaseIconData.back,
                        semanticLabel: backLabel,
                        kind: const BaseTertiaryButtonKind(),
                        size: const BaseCompactButtonSize(),
                        onPressed: onBack,
                      ),
                    if (progress != null) ...[
                      const SizedBox(width: 12),
                      Expanded(child: progress!),
                    ] else
                      Expanded(
                        child: BaseTextWidget(
                          header,
                          role: BaseTextRole.headingMedium,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    bodyBeforeTitle ? 28 : 16,
                    20,
                    24,
                  ),
                  children: [
                    if (section != null) ...[
                      BaseTextWidget(
                        section!,
                        role: BaseTextRole.paragraphSmall,
                        tone: BaseTextTone.secondary,
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (bodyBeforeTitle) ...[body, const SizedBox(height: 24)],
                    if (leadingBody != null) ...[
                      leadingBody!,
                      const SizedBox(height: 20),
                    ],
                    Semantics(
                      header: true,
                      child: BaseTextWidget(
                        title,
                        role: bodyBeforeTitle
                            ? BaseTextRole.display
                            : BaseTextRole.onboardingHeading,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 12),
                      BaseTextWidget(
                        description!,
                        tone: BaseTextTone.secondary,
                      ),
                    ],
                    if (!bodyBeforeTitle) ...[const SizedBox(height: 26), body],
                  ],
                ),
              ),
              if (actions.isNotEmpty || footer != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < actions.length; index++) ...[
                        if (index > 0) const SizedBox(height: 12),
                        actions[index],
                      ],
                      if (footer != null) ...[
                        const SizedBox(height: 12),
                        footer!,
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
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
                    child: BaseTextWidget(
                      title,
                      role: BaseTextRole.headingLarge,
                    ),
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
}
