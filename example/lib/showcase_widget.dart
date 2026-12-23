import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

final class ShowcaseWidget extends StatefulWidget {
  const ShowcaseWidget({
    super.key,
    required this.onThemeChanged,
    required this.onDiaryPressed,
  });
  final VoidCallback onThemeChanged;
  final VoidCallback onDiaryPressed;

  @override
  State<ShowcaseWidget> createState() => _ShowcaseWidgetState();
}

final class _ShowcaseWidgetState extends State<ShowcaseWidget> {
  bool _checked = true;
  bool _toggled = false;
  String _selected = 'daily';
  String _name = '';

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            BaseNavigationHeaderWidget(
              title: 'Components',
              actions: [
                BaseButtonWidget.icon(
                  icon: Icons.dark_mode_outlined,
                  semanticLabel: 'Change theme',
                  onPressed: widget.onThemeChanged,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const BaseTextWidget('Base Flutter', role: BaseTextRole.display),
            const BaseTextWidget(
              'Reusable foundations, controls and interaction states.',
              tone: BaseTextTone.secondary,
            ),
            const SizedBox(height: 24),
            const BaseSectionHeaderWidget(title: 'Actions'),
            const SizedBox(height: 12),
            BaseButtonWidget.label(
              label: 'Nutrition diary',
              icon: Icons.arrow_forward,
              expand: true,
              onPressed: widget.onDiaryPressed,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: BaseButtonWidget.label(
                    label: 'Secondary',
                    kind: BaseButtonKind.secondary,
                    onPressed: () => setState(() => _checked = !_checked),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: BaseButtonWidget.label(label: 'Disabled'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const BaseButtonWidget.label(
              label: 'Loading',
              isLoading: true,
              expand: true,
            ),
            const SizedBox(height: 24),
            const BaseSectionHeaderWidget(title: 'Inputs and selection'),
            const SizedBox(height: 12),
            BaseTextFieldWidget(
              label: 'Your name',
              hint: 'Enter a name',
              onChanged: (value) => setState(() => _name = value),
            ),
            const SizedBox(height: 8),
            BaseSelectionWidget(
              label: 'Remember preferences',
              value: _checked,
              onChanged: (value) => setState(() => _checked = value),
            ),
            BaseSelectionWidget(
              label: 'Notifications',
              subtitle: 'Receive reminders',
              kind: BaseSelectionKind.toggle,
              value: _toggled,
              onChanged: (value) => setState(() => _toggled = value),
            ),
            const SizedBox(height: 12),
            BaseSegmentedControlWidget(
              segments: const [
                BaseSegment(value: 'daily', label: 'Daily'),
                BaseSegment(value: 'weekly', label: 'Weekly'),
                BaseSegment(value: 'monthly', label: 'Monthly'),
              ],
              value: _selected,
              onChanged: (value) => setState(() => _selected = value),
            ),
            const SizedBox(height: 24),
            const BaseSectionHeaderWidget(title: 'Content'),
            const SizedBox(height: 12),
            BaseCardWidget(
              style: BaseCardStyle.outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseListItemWidget(
                    leading: BaseAvatarWidget(
                      label: 'Sample profile',
                      fallback: _name.isEmpty
                          ? 'P'
                          : _name.substring(0, 1).toUpperCase(),
                    ),
                    title: _name.isEmpty ? 'Your profile' : _name,
                    subtitle: 'Account settings',
                    trailing: const BaseBadgeWidget(
                      label: 'Active',
                      tone: BaseTextTone.positive,
                    ),
                  ),
                  BaseProgressWidget(
                    segments: [
                      BaseProgressSegment(value: 70, color: colors.positive),
                      BaseProgressSegment(
                        value: 30,
                        color: colors.backgroundTertiary,
                      ),
                    ],
                    semanticLabel: '70 percent complete',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
