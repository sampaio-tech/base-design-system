import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import 'showcase/icon_library_widget.dart';

final class ShowcaseWidget extends StatefulWidget {
  const ShowcaseWidget({
    super.key,
    required this.onThemeChanged,
    required this.onDiaryPressed,
    required this.onExamplesPressed,
  });
  final VoidCallback onThemeChanged;
  final VoidCallback onDiaryPressed;
  final VoidCallback onExamplesPressed;

  @override
  State<ShowcaseWidget> createState() => _ShowcaseWidgetState();
}

final class _ShowcaseWidgetState extends State<ShowcaseWidget> {
  bool _checked = true;
  bool _toggled = false;
  String _selected = 'daily';
  String _name = '';
  String _tab = 'Overview';
  double _intensity = 6;
  bool _saved = false;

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
                BaseButtonWidget.assetIcon(
                  icon: BaseIconData.moon,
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
              assetIcon: BaseIconData.next,
              expand: true,
              onPressed: widget.onDiaryPressed,
            ),
            const SizedBox(height: 8),
            BaseButtonWidget.label(
              label: 'Screen examples',
              assetIcon: BaseIconData.next,
              expand: true,
              kind: const BaseSecondaryButtonKind(),
              onPressed: widget.onExamplesPressed,
            ),
            const SizedBox(height: 8),
            BaseButtonWidget.label(
              label: 'Icon library',
              assetIcon: BaseIconData.next,
              kind: const BaseSecondaryButtonKind(),
              expand: true,
              onPressed: () {
                final theme = BaseThemeWidget.of(context);
                Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (context) => BaseThemeWidget(
                      data: theme,
                      child: const IconLibraryWidget(),
                    ),
                  ),
                );
              },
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
            const BaseSectionHeaderWidget(title: 'Navigation and feedback'),
            const SizedBox(height: 12),
            BaseTabsWidget(
              tabs: const [
                BaseTab(value: 'Overview', label: 'Overview'),
                BaseTab(value: 'Activity', label: 'Activity'),
                BaseTab(value: 'History', label: 'History'),
                BaseTab(value: 'Disabled', label: 'Disabled', enabled: false),
              ],
              value: _tab,
              onChanged: (value) => setState(() => _tab = value),
            ),
            const SizedBox(height: 16),
            BaseTextWidget('Selected: $_tab', tone: BaseTextTone.secondary),
            const SizedBox(height: 16),
            BaseSliderWidget(
              label: 'Intensity',
              value: _intensity,
              min: 0,
              max: 10,
              divisions: 10,
              valueLabel: '${_intensity.round()} / 10',
              onChanged: (value) => setState(() => _intensity = value),
            ),
            const SizedBox(height: 12),
            BaseButtonWidget.label(
              label: 'Save preferences',
              expand: true,
              onPressed: () {
                setState(() => _saved = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    behavior: SnackBarBehavior.floating,
                    content: BaseSnackbarWidget(
                      message: 'Preferences saved',
                      leadingAsset: BaseIconData.success,
                      actionLabel: 'Undo',
                      onAction: () {
                        setState(() => _saved = false);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      },
                    ),
                  ),
                );
              },
            ),
            if (_saved)
              const BaseTextWidget('Saved', tone: BaseTextTone.positive),
            const SizedBox(height: 8),
            BaseButtonWidget.label(
              label: 'Open confirmation',
              kind: BaseButtonKind.secondary,
              expand: true,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => BaseDialogWidget(
                  title: 'Reset preferences?',
                  description:
                      'This resets the example controls to their original values.',
                  actions: [
                    BaseButtonWidget.label(
                      label: 'Reset',
                      expand: true,
                      onPressed: () {
                        setState(() {
                          _intensity = 6;
                          _tab = 'Overview';
                          _saved = false;
                        });
                        Navigator.of(dialogContext).pop();
                      },
                    ),
                    BaseButtonWidget.label(
                      label: 'Cancel',
                      kind: BaseButtonKind.secondary,
                      expand: true,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const BaseSkeletonWidget(width: double.infinity, height: 16),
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
