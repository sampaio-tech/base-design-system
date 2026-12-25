import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/report_copy.dart';
import 'hevy_intro_widget.dart';
import 'hevy_stage.dart';
import 'hevy_units.dart';

final class MemberPreferencesWidget extends StatefulWidget {
  const MemberPreferencesWidget({super.key, required this.initial});

  final TrainingIntroduction initial;

  @override
  State<MemberPreferencesWidget> createState() =>
      _MemberPreferencesWidgetState();
}

final class _MemberPreferencesWidgetState
    extends State<MemberPreferencesWidget> {
  late TrainingIntroduction draft = widget.initial;
  bool closing = false;

  void close([TrainingIntroduction? result]) {
    if (!mounted || closing || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    closing = true;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HevyUnitsWidget(
          state: draft,
          onChange: (value) => setState(() => draft = value),
        ),
        const SizedBox(height: 16),
        BasePressButtonWidget(
          onPressed: () => close(draft),
          child: Text(labels.saveButtonLabel),
        ),
        TextButton(
          onPressed: () => close(),
          child: Text(labels.cancelButtonLabel),
        ),
      ],
    );
  }
}

final class MemberMeasurementWidget extends StatefulWidget {
  const MemberMeasurementWidget({
    super.key,
    required this.unit,
    this.label,
    this.centimeters,
  });

  final HevyUnit unit;
  final String? label;
  final double? centimeters;

  @override
  State<MemberMeasurementWidget> createState() =>
      _MemberMeasurementWidgetState();
}

final class _MemberMeasurementWidgetState
    extends State<MemberMeasurementWidget> {
  late double? value = widget.centimeters;
  bool closing = false;
  late final initial = widget.centimeters == null
      ? ''
      : widget.unit.format(widget.centimeters!, false);

  void change(String input) {
    final text = input.trim().replaceAll(',', '.');
    final number = RegExp(r'^\d+([.]\d+)?$').hasMatch(text)
        ? double.tryParse(text)
        : null;
    final metric = number == null
        ? null
        : initial.isNotEmpty && number == double.parse(initial)
        ? widget.centimeters
        : widget.unit.metric(number);
    setState(() {
      final minimum = widget.centimeters == null ? .1 : 1.0;
      value = metric != null && metric >= minimum && metric < 1000
          ? metric
          : null;
    });
  }

  void close([double? result]) {
    if (!mounted || closing || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    closing = true;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final copy = ReportCopy.of(context);
    final labels = MaterialLocalizations.of(context);
    final field = TextFormField(
      initialValue: copy.portuguese ? initial.replaceAll('.', ',') : initial,
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: widget.label ?? copy.body,
        suffixText: widget.unit.symbol,
      ),
      onChanged: change,
      onFieldSubmitted: (_) {
        if (value != null) close(value);
      },
    );
    final save = FilledButton(
      onPressed: value == null ? null : () => close(value),
      child: Text(labels.saveButtonLabel),
    );
    final cancel = TextButton(
      onPressed: () => close(),
      child: Text(labels.cancelButtonLabel),
    );
    if (widget.label == null) {
      return AlertDialog(
        scrollable: true,
        title: Text(copy.add),
        content: field,
        actions: [cancel, save],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [field, const SizedBox(height: 16), save, cancel],
    );
  }
}
