import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'ledger_widget.dart';
import 'server_copy.dart';
import 'server_stage.dart';

final class ForecastSummaryWidget extends StatelessWidget {
  const ForecastSummaryWidget({
    super.key,
    required this.book,
    required this.estimate,
    required this.remaining,
    required this.month,
    required this.goal,
    required this.edit,
    required this.simulate,
  });

  final ShiftBook book;
  final int estimate, remaining, goal;
  final String month;
  final VoidCallback edit, simulate;

  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final registered = book.income;
    final description = LedgerPalette.type(16, color: colors.contentSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: colors.borderOpaque),
        const SizedBox(height: 22),
        LedgerAmountWidget(copy.illustrative, copy.money(estimate)),
        const SizedBox(height: 10),
        Text(
          copy.sampleBasis(book.items.length, book.average),
          style: LedgerPalette.type(15, color: colors.contentSecondary),
        ),
        const SizedBox(height: 22),
        ExcludeSemantics(
          child: SizedBox(
            height: 20,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (estimate <= 0)
                  Expanded(child: ColoredBox(color: colors.backgroundSecondary))
                else ...[
                  if (registered > 0)
                    Expanded(
                      flex: registered,
                      child: const ForecastSwatchWidget(),
                    ),
                  if (registered > 0 && estimate > registered)
                    const SizedBox(width: 4),
                  if (estimate > registered)
                    Expanded(
                      flex: estimate - registered,
                      child: const ForecastSwatchWidget(striped: true),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        LedgerLineWidget(
          copy.logged,
          copy.money(registered),
          leading: const ForecastSwatchWidget(),
        ),
        LedgerLineWidget(
          copy.remaining,
          copy.money(estimate - registered),
          leading: const ForecastSwatchWidget(striped: true),
        ),
        const SizedBox(height: 10),
        Divider(height: 1, color: colors.borderOpaque),
        const SizedBox(height: 20),
        Text(
          copy.entries[const ServerSchedule().position],
          style: LedgerPalette.type(
            19,
            weight: FontWeight.w800,
            color: colors.contentPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          copy.forecastHint(remaining, book.average),
          style: description.copyWith(height: 1.44),
        ),
        const SizedBox(height: 24),
        LedgerLineWidget(
          copy.monthlyGoal(month),
          copy.money(goal),
          leading: const LedgerSpotWidget.goal(),
          onTap: edit,
        ),
        const SizedBox(height: 12),
        LedgerActionWidget(copy.simulate, onPressed: simulate),
        const SizedBox(height: 20),
      ],
    );
  }
}

final class ForecastSwatchWidget extends StatelessWidget {
  const ForecastSwatchWidget({super.key, this.striped = false});
  final bool striped;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: ColoredBox(
        color: striped ? colors.warning : colors.accent,
        child: CustomPaint(
          size: const Size.square(14),
          painter: striped ? _ForecastStripes(colors.borderSelected) : null,
        ),
      ),
    );
  }
}

final class _ForecastStripes extends CustomPainter {
  const _ForecastStripes(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;
    for (double left = 3; left < size.width; left += 11) {
      canvas.drawLine(
        Offset(left, size.height - 3),
        Offset(left + 8, 3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ForecastStripes oldDelegate) =>
      color != oldDelegate.color;
}

final class ForecastTabsWidget extends StatelessWidget {
  const ForecastTabsWidget({
    super.key,
    required this.titles,
    required this.onSelect,
  });
  final List<String> titles;
  final ValueChanged<ServerStage> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    const destinations = [
      (ServerCalendar(), BaseIconData.calendar),
      (ServerForecast(), BaseIconData.chart),
      (ServerTotals(), BaseIconData.chart),
      (ServerGoals(), BaseIconData.star),
      (ServerMore(), BaseIconData.menu),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderOpaque)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.only(top: 7, bottom: 32),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, (destination, icon)) in destinations.indexed)
              Expanded(
                child: Semantics(
                  selected: destination is ServerForecast,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelect(destination),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 42,
                          height: 32,
                          child: destination is ServerForecast
                              ? DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: LedgerPalette.gold,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: CustomPaint(
                                      size: Size(24, 18),
                                      painter: _TrendArrow(),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: BaseIconWidget(
                                    icon,
                                    size: 29,
                                    color: colors.contentSecondary,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          titles[index],
                          textAlign: TextAlign.center,
                          style: LedgerPalette.type(
                            12,
                            weight: destination is ServerForecast
                                ? FontWeight.w800
                                : FontWeight.w700,
                            color: destination is ServerForecast
                                ? colors.contentPrimary
                                : colors.contentSecondary,
                          ),
                        ),
                      ],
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

final class _TrendArrow extends CustomPainter {
  const _TrendArrow();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(1, 15)
        ..lineTo(8, 8)
        ..lineTo(13, 12)
        ..lineTo(22, 3)
        ..moveTo(15, 3)
        ..lineTo(22, 3)
        ..lineTo(22, 10),
      Paint()
        ..color = LedgerPalette.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrendArrow oldDelegate) => false;
}
