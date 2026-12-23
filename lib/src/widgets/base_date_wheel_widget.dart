import 'package:flutter/cupertino.dart';

import '../theme/exports.dart';

final class BaseDateWheelWidget extends StatelessWidget {
  const BaseDateWheelWidget({
    super.key,
    required this.initialDate,
    required this.minimumDate,
    required this.maximumDate,
    required this.onChanged,
  });

  final DateTime initialDate;
  final DateTime minimumDate;
  final DateTime maximumDate;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    return CupertinoTheme(
      data: CupertinoThemeData(
        brightness: theme.brightness,
        textTheme: CupertinoTextThemeData(
          dateTimePickerTextStyle: theme.typography
              .style(BaseTextRole.labelLarge)
              .copyWith(color: theme.colors.contentPrimary),
        ),
      ),
      child: SizedBox(
        height: 208,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: initialDate,
          minimumDate: minimumDate,
          maximumDate: maximumDate,
          onDateTimeChanged: onChanged,
        ),
      ),
    );
  }
}
