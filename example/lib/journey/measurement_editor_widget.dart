part of 'profile_widget.dart';

@immutable
sealed class _MeasurementUnit {
  const _MeasurementUnit();

  String height(int centimeters, JourneyCopy copy);
  String weight(int kilograms, JourneyCopy copy);
}

final class _Metric extends _MeasurementUnit {
  const _Metric();

  @override
  String height(int centimeters, JourneyCopy copy) => '$centimeters cm';

  @override
  String weight(int kilograms, JourneyCopy copy) => '$kilograms kg';
}

final class _Imperial extends _MeasurementUnit {
  const _Imperial();

  String decimal(double value, JourneyCopy copy) {
    final text = value.toStringAsFixed(1);
    return copy.portuguese ? text.replaceAll('.', ',') : text;
  }

  @override
  String height(int centimeters, JourneyCopy copy) =>
      '${decimal(centimeters / 2.54, copy)} in';

  @override
  String weight(int kilograms, JourneyCopy copy) =>
      '${decimal(kilograms * 2.20462, copy)} lb';
}

@immutable
final class _Measurements {
  const _Measurements({
    this.centimeters = 175,
    this.kilograms = 70,
    this.unit = const _Metric(),
  });

  final int centimeters, kilograms;
  final _MeasurementUnit unit;

  _Measurements copyWith({
    int? centimeters,
    int? kilograms,
    _MeasurementUnit? unit,
  }) => _Measurements(
    centimeters: centimeters ?? this.centimeters,
    kilograms: kilograms ?? this.kilograms,
    unit: unit ?? this.unit,
  );

  String summary(JourneyCopy copy) =>
      '${unit.height(centimeters, copy)} · ${unit.weight(kilograms, copy)}';
}

final class _MeasurementControlsWidget extends StatelessWidget {
  const _MeasurementControlsWidget({
    required this.value,
    required this.onUnit,
    required this.onHeight,
    required this.onWeight,
  });

  final _Measurements value;
  final ValueChanged<_MeasurementUnit> onUnit;
  final ValueChanged<int> onHeight, onWeight;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              for (final unit in const [_Metric(), _Imperial()])
                Expanded(
                  child: Semantics(
                    selected: unit == value.unit,
                    inMutuallyExclusiveGroup: true,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: unit == value.unit
                            ? colors.contentPrimary
                            : colors.backgroundSecondary,
                        foregroundColor: unit == value.unit
                            ? colors.contentInverse
                            : colors.contentPrimary,
                      ),
                      onPressed: () => onUnit(unit),
                      child: Text(
                        unit is _Metric ? copy.metric : 'Imperial',
                        style: const TextStyle(
                          fontFamily: 'UberMoveText-Medium',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        BaseWheelGroupWidget(
          children: [
            Expanded(
              child: Semantics(
                label: copy.measurementHeight,
                child: BaseValueWheelWidget(
                  style: wheelStyle(context),
                  start: 60,
                  end: 250,
                  value: value.centimeters,
                  label: (number) => value.unit.height(number, copy),
                  onChange: onHeight,
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                label: copy.measurementWeight,
                child: BaseValueWheelWidget(
                  style: wheelStyle(context),
                  start: 20,
                  end: 350,
                  value: value.kilograms,
                  label: (number) => value.unit.weight(number, copy),
                  onChange: onWeight,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _MeasurementEditorWidget extends StatefulWidget {
  const _MeasurementEditorWidget(this.initial);
  final _Measurements initial;

  @override
  State<_MeasurementEditorWidget> createState() =>
      _MeasurementEditorWidgetState();
}

final class _MeasurementEditorWidgetState
    extends State<_MeasurementEditorWidget> {
  late _Measurements draft = widget.initial;
  final scrolling = <BuildContext>{};
  bool closing = false;

  bool trackWheel(ScrollNotification notification) {
    final source = notification.context;
    if (source != null && notification.metrics is FixedExtentMetrics) {
      if (notification is ScrollStartNotification) scrolling.add(source);
      if (notification is ScrollEndNotification) scrolling.remove(source);
    }
    return false;
  }

  void close([_Measurements? result]) {
    if (closing || ModalRoute.of(context)?.isCurrent != true) return;
    if (result != null && scrolling.isNotEmpty) return;
    closing = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return BaseScaffoldWidget(
      minimum: const EdgeInsets.fromLTRB(20, 44, 20, 26),
      header: SetupProgressWidget(page: 8, onPrevious: close),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          JourneyTextWidget(copy.measure, 14, 20, muted: true),
          const SizedBox(height: 19),
          JourneyTextWidget(copy.measureTitle, 32, 36, bold: true),
          const SizedBox(height: 12),
          JourneyTextWidget(copy.measureDetail, 16, 23, muted: true),
          const SizedBox(height: 25),
          NotificationListener<ScrollNotification>(
            onNotification: trackWheel,
            child: _MeasurementControlsWidget(
              value: draft,
              onUnit: (unit) =>
                  setState(() => draft = draft.copyWith(unit: unit)),
              onHeight: (value) => draft = draft.copyWith(centimeters: value),
              onWeight: (value) => draft = draft.copyWith(kilograms: value),
            ),
          ),
        ],
      ),
      footer: EntryActionsWidget(
        title: copy.saveMeasurements,
        onPressed: () => close(draft),
        secondary: MaterialLocalizations.of(context).cancelButtonLabel,
        onSecondary: close,
      ),
    );
  }
}
