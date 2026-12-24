import 'dart:math' as math;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../macros/illustration.dart';
import '../macros/macros_data.dart'
    show Breakfast, Entry, Food, Journal, Meal, Nutrition;
import 'health_data.dart';

part 'health_controls_widget.dart';
part 'health_home_widget.dart';
part 'health_intake_widget.dart';
part 'health_sheet_widget.dart';

final class HealthGroupWidget extends StatelessWidget {
  const HealthGroupWidget({
    super.key,
    required this.presentation,
    required this.open,
  });
  final HealthPresentation presentation;
  final ValueChanged<HealthRoute> open;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseSectionHeaderWidget(title: presentation.name),
        for (final (index, stage) in HealthStage.order.indexed)
          BaseListItemWidget(
            key: ValueKey('${presentation.prefix}/screen/$index'),
            title: copy(stage.english, stage.portuguese),
            trailing: const BaseIconWidget(BaseIconData.following),
            onPressed: () => open((presentation: presentation, stage: stage)),
          ),
      ],
    );
  }
}

final class HealthFlowWidget extends StatefulWidget {
  const HealthFlowWidget({
    super.key,
    required this.initial,
    required this.session,
    required this.onChanged,
    required this.onExit,
  });
  final HealthRoute initial;
  final HealthSession session;
  final ValueChanged<HealthSession> onChanged;
  final VoidCallback onExit;
  @override
  State<HealthFlowWidget> createState() => _HealthFlowWidgetState();
}

final class _HealthFlowWidgetState extends State<HealthFlowWidget> {
  late bool daily = widget.initial.stage is HealthIntake;
  bool busy = false;
  bool get vivid => widget.initial.presentation is HealthIcons;
  HealthCopy get copy => HealthCopy.of(context);

  @override
  void initState() {
    super.initState();
    if (widget.initial.stage is HealthActions) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) quick();
      });
    }
  }

  void back() {
    if (daily) {
      setState(() => daily = false);
    } else {
      widget.onExit();
    }
  }

  Future<T?> present<T>(Widget child, double height) =>
      BaseAdaptiveSheetWidget.show<T>(
        context,
        preferredHeight: height,
        usePrimarySurface: true,
        padding: const EdgeInsets.fromLTRB(18, 32, 18, 12),
        child: BaseThemeWidget(data: BaseThemeWidget.of(context), child: child),
      );

  Future<void> details(String title) async {
    if (busy) return;
    busy = true;
    await present<void>(HealthNoticeWidget(title: title), 246);
    busy = false;
  }

  Future<void> chooseDay() async {
    if (busy) return;
    busy = true;
    final value = await present<DateTime>(
      HealthDateWidget(day: widget.session.day),
      458,
    );
    busy = false;
    if (mounted && value != null) {
      widget.onChanged(widget.session.select(value));
    }
  }

  Future<void> quick() async {
    if (busy) return;
    busy = true;
    final choice = await present<LoggingMethod>(
      HealthActionsWidget(vivid: vivid),
      372,
    );
    busy = false;
    if (!mounted || choice == null) return;
    if (choice is FavoritesMethod) {
      await edit(const Breakfast(), adding: true);
    } else {
      await details(
        choice is PhotoMethod
            ? copy('Photo or barcode', 'Foto ou código de barras')
            : copy('Text or voice', 'Texto ou voz'),
      );
    }
  }

  Future<void> edit(Meal meal, {bool adding = false}) async {
    if (busy) return;
    busy = true;
    final original = widget.session;
    final result = await present<Journal>(
      HealthEditorWidget(session: original, initial: meal, adding: adding),
      adding ? 462 : 508,
    );
    busy = false;
    if (mounted && result != null) widget.onChanged(original.save(result));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final date = session.day == HealthSession.today
        ? copy.today
        : MaterialLocalizations.of(context).formatMediumDate(session.day);
    return BaseFlowWidget<HealthStage>(
      steps: [const HealthHome(), if (daily) const HealthIntake()],
      onBack: back,
      builder: (context, step) => step is HealthIntake
          ? HealthIntakeWidget(
              vivid: vivid,
              session: session,
              date: date,
              onDay: chooseDay,
              onBack: back,
              onAdd: quick,
              onMeal: edit,
              onDetails: details,
            )
          : HealthHomeWidget(
              vivid: vivid,
              session: session,
              date: date,
              onDay: chooseDay,
              onAdd: quick,
              onDetails: details,
              onOpen: () => setState(() => daily = true),
            ),
    );
  }
}
