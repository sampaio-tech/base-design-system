import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import '../journey/concept_widget.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart';
import 'journey_group_widget.dart';
import 'demo_flow_widget.dart';
import 'showcase_registry.dart';

final class ShowcaseRouteIndexWidget extends StatefulWidget {
  const ShowcaseRouteIndexWidget({
    super.key,
    this.onBack,
    this.startWithFlows = false,
    this.onThemeChanged,
    this.cameraPhotograph,
  });
  final bool startWithFlows;
  final ImageProvider<Object>? cameraPhotograph;
  final VoidCallback? onThemeChanged;
  final VoidCallback? onBack;
  @override
  State<ShowcaseRouteIndexWidget> createState() =>
      _ShowcaseRouteIndexWidgetState();
}

final class _ShowcaseRouteIndexWidgetState
    extends State<ShowcaseRouteIndexWidget> {
  late bool flows = widget.startWithFlows;
  (Concept, JourneyStep)? entry;
  int revision = 0;
  void close() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => entry = null);
  }

  void open(Concept concept, JourneyStep step) =>
      setState(() => entry = (concept, step));

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final copy = JourneyCopy.of(context);
    final onBack = widget.onBack;
    if (entry case (final concept, final step)) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: ConceptWidget(
          concept: concept,
          child: JourneyWidget(
            key: ValueKey(revision),
            start: step,
            onExit: close,
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: copy.flowIndex,
                icon: const Icon(Icons.grid_view),
                onPressed: close,
              ),
              IconButton(
                tooltip: copy.resetScreen,
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => revision++);
                },
              ),
              if (widget.onThemeChanged != null)
                IconButton(
                  tooltip: copy.switchTheme,
                  icon: const Icon(Icons.brightness_6),
                  onPressed: widget.onThemeChanged,
                ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: PageStorageKey(flows),
          padding: const EdgeInsets.all(16),
          children: [
            BaseNavigationHeaderWidget(
              title: flows ? copy.flowIndex : 'Screen examples',
              leading: onBack == null
                  ? null
                  : BaseButtonWidget.assetIcon(
                      icon: BaseIconData.back,
                      semanticLabel: 'Back to components',
                      kind: const BaseTertiaryButtonKind(),
                      onPressed: onBack,
                    ),
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.grid_view),
                  onPressed: () => setState(() => flows = !flows),
                  label: Text(flows ? copy.otherExamples : copy.flowIndex),
                ),
                if (flows && widget.onThemeChanged != null)
                  IconButton(
                    tooltip: copy.switchTheme,
                    icon: const Icon(Icons.brightness_6),
                    onPressed: widget.onThemeChanged,
                  ),
              ],
            ),
            if (flows) ...[
              for (final concept in <Concept>[
                const MacroSecret(),
                const Fitness(),
                Camera(photograph: widget.cameraPhotograph),
                const Menu(),
              ])
                JourneyGroupWidget(concept: concept, onOpen: open),
            ] else ...[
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
          ],
        ),
      ),
    );
  }
}
