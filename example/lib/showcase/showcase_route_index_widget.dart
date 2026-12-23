import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import 'demo_flow_widget.dart';
import 'showcase_registry.dart';

final class ShowcaseRouteIndexWidget extends StatelessWidget {
  const ShowcaseRouteIndexWidget({super.key, this.onBack});
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            BaseNavigationHeaderWidget(
              title: 'Screen examples',
              leading: onBack == null
                  ? null
                  : BaseButtonWidget.assetIcon(
                      icon: BaseIconData.back,
                      semanticLabel: 'Back to components',
                      kind: const BaseTertiaryButtonKind(),
                      onPressed: onBack,
                    ),
            ),
            const SizedBox(height: 12),
            BaseTextWidget(
              '${ShowcaseRegistry.routes.length} interactive examples',
              tone: BaseTextTone.secondary,
            ),
            const SizedBox(height: 24),
            for (final flow in ShowcaseRegistry.flows) ...[
              BaseSectionHeaderWidget(title: flow.title),
              const SizedBox(height: 8),
              for (final route in ShowcaseRegistry.routes.where(
                (route) => route.flow == flow,
              ))
                BaseListItemWidget(
                  key: ValueKey(route.id),
                  title: route.step.title,
                  subtitle: 'Step ${route.index + 1} of ${flow.steps.length}',
                  trailing: const BaseIconWidget(BaseIconData.following),
                  showDivider: true,
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (context) => BaseThemeWidget(
                        data: theme,
                        child: DemoFlowWidget(route: route),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}
