import 'base_selection_motion_widget.dart';
import 'package:flutter/material.dart';

import '../theme/exports.dart';
import 'base_text_widget.dart';

@immutable
final class BaseNavigationDestination<Value> {
  const BaseNavigationDestination({
    required this.value,
    required this.label,
    required this.icon,
    this.selectedIcon,
  });
  final Value value;
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

final class BaseBottomNavigationWidget<Value> extends StatelessWidget {
  const BaseBottomNavigationWidget({
    super.key,
    required this.destinations,
    required this.value,
    required this.onChanged,
  });

  final List<BaseNavigationDestination<Value>> destinations;
  final Value value;
  final ValueChanged<Value> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.backgroundPrimary,
          border: Border(top: BorderSide(color: colors.borderOpaque)),
        ),
        child: Row(
          children: [
            for (final destination in destinations)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: destination.value == value,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onChanged(destination.value),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BaseSelectionMotionWidget(
                              alwaysVisible: true,
                              selected: destination.value == value,
                              child: Icon(
                                destination.value == value
                                    ? destination.selectedIcon ??
                                          destination.icon
                                    : destination.icon,
                                color: destination.value == value
                                    ? colors.contentPrimary
                                    : colors.contentSecondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            BaseTextWidget(
                              destination.label,
                              animateTone: true,
                              role: destination.value == value
                                  ? BaseTextRole.labelSmall
                                  : BaseTextRole.caption,
                              tone: destination.value == value
                                  ? BaseTextTone.primary
                                  : BaseTextTone.secondary,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
