import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'copy.dart';
import 'macro_onboarding_widget.dart';
import 'nutrition_icon_widget.dart';

final class MacroPreferencesWidget extends StatelessWidget {
  const MacroPreferencesWidget({
    super.key,
    required this.page,
    required this.children,
    required this.onPrevious,
    required this.onNext,
  }) : assert(page == 6 || page == 9);
  final int page;
  final List<Widget> children;
  final VoidCallback onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final theme = MacroAppearance.theme(context);
    final colors = theme.colors;
    final goal = page == 6;
    final compact = MediaQuery.sizeOf(context).width < 365;
    final progress = '$page ${copy.ofWord} 12';
    return BaseThemeWidget(
      data: theme,
      child: BaseScaffoldWidget(
        minimum: const EdgeInsets.fromLTRB(20, 46, 20, 38),
        header: Row(
          children: [
            Transform.translate(
              offset: Offset(
                Directionality.of(context) == TextDirection.ltr ? -10 : 10,
                0,
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  actionIconTheme: ActionIconThemeData(
                    backButtonIconBuilder: (context) =>
                        const BaseIconWidget(BaseIconData.back, size: 36),
                  ),
                ),
                child: BackButton(onPressed: onPrevious),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: LinearProgressIndicator(
                semanticsLabel: progress,
                value: page / 12,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: colors.accent,
                backgroundColor: colors.borderOpaque,
              ),
            ),
            const SizedBox(width: 14),
            ExcludeSemantics(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .35,
                ),
                child: Text(
                  progress,
                  textAlign: TextAlign.end,
                  style: MacroAppearance.type(
                    15,
                    20,
                    colors.contentSecondary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 15),
            Text(
              copy.preferences,
              style: MacroAppearance.type(
                15,
                20,
                colors.accent,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 23),
            Semantics(
              header: true,
              child: Text(
                goal ? copy.goalTitle : copy.tracking,
                style: MacroAppearance.type(
                  compact ? 28 : 33,
                  compact ? 33 : 38,
                  colors.contentPrimary,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              goal ? copy.goalPrompt : copy.trackingDetail,
              style: MacroAppearance.type(
                goal ? 17 : 16,
                24,
                colors.contentSecondary,
              ),
            ),
            SizedBox(height: goal ? 26 : 13),
            ...children,
            SizedBox(height: goal ? 26 : 16),
            Container(
              constraints: const BoxConstraints(minHeight: 82),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: colors.backgroundTertiary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  if (goal)
                    BaseIconWidget(
                      BaseIconData.info,
                      size: 28,
                      color: colors.accent,
                    )
                  else
                    const MacroChartWidget(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      goal ? copy.goalNote : copy.metricNote,
                      style: MacroAppearance.type(
                        15,
                        22,
                        colors.contentPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        footer: MacroActionWidget(copy.next, onPressed: onNext),
      ),
    );
  }
}

final class MacroGoalWidget extends StatelessWidget {
  const MacroGoalWidget({
    super.key,
    required this.title,
    required this.symbol,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final IconData symbol;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final radius = BorderRadius.circular(16);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration;
    return Semantics(
      enabled: true,
      container: true,
      selected: selected,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        animationDuration: duration,
        color: selected
            ? colors.backgroundTertiary
            : colors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? colors.accent : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 21, 14),
            child: Row(
              children: [
                if (symbol == Icons.track_changes)
                  CustomPaint(
                    size: const Size.square(40),
                    painter: _Target(colors.contentPrimary),
                  )
                else
                  NutritionIconWidget(symbol, size: 40),
                const SizedBox(width: 17),
                Expanded(
                  child: Text(
                    title,
                    style: MacroAppearance.type(
                      18,
                      24,
                      colors.contentPrimary,
                      weight: selected ? FontWeight.w800 : FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: duration,
                  width: 24,
                  height: 24,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: selected ? colors.accent : colors.borderSelected,
                    ),
                  ),
                  child: BaseSelectionMotionWidget(
                    selected: selected,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class MacroMetricWidget extends StatelessWidget {
  const MacroMetricWidget({
    super.key,
    required this.title,
    required this.detail,
    required this.leading,
    required this.active,
    required this.onChanged,
    required this.divider,
  });
  final String title, detail;
  final Widget leading;
  final bool active, divider;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final stacked =
        MediaQuery.textScalerOf(context).scale(16) * 16 >
        MediaQuery.sizeOf(context).width - 40;
    final control = ExcludeFocus(
      child: ExcludeSemantics(
        child: Switch.adaptive(
          padding: EdgeInsets.zero,
          value: active,
          activeTrackColor: colors.accent,
          inactiveTrackColor: colors.borderSelected,
          activeThumbColor: colors.contentInverse,
          inactiveThumbColor: Colors.white,
          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          onChanged: onChanged,
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        toggled: active,
        enabled: true,
        child: InkWell(
          onTap: () => onChanged(!active),
          child: Row(
            children: [
              SizedBox(width: 44, child: Center(child: leading)),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 76),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    border: divider
                        ? Border(bottom: BorderSide(color: colors.borderOpaque))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: MacroAppearance.type(
                                17,
                                22,
                                colors.contentPrimary,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              detail,
                              style: MacroAppearance.type(
                                15,
                                20,
                                colors.contentSecondary,
                              ),
                            ),
                            if (stacked)
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: control,
                              ),
                          ],
                        ),
                      ),
                      if (!stacked) ...[const SizedBox(width: 10), control],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class MacroChartWidget extends StatelessWidget {
  const MacroChartWidget({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 28,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (height, color) in [
          (13.0, BaseThemeWidget.of(context).colors.accent),
          (27.0, const Color(0xff19bd97)),
          (20.0, const Color(0xffff614d)),
        ])
          Container(
            width: 6,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    ),
  );
}

final class MacroScaleWidget extends StatelessWidget {
  const MacroScaleWidget({super.key});
  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(32), painter: _ScaleFace());
}

final class _ScaleFace extends CustomPainter {
  const _ScaleFace();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xff866cf2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 5, 20, 11),
        const Radius.circular(4),
      ),
      paint..color = Colors.white,
    );
    paint
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = MacroAppearance.ink;
    canvas.drawLine(const Offset(16, 14), const Offset(20, 8), paint);
    paint
      ..strokeWidth = 3
      ..color = const Color(0xffcfc5ff);
    for (final left in [8.0, 24.0]) {
      canvas.drawLine(Offset(left, 22), Offset(left, 26), paint);
    }
  }

  @override
  bool shouldRepaint(_ScaleFace oldDelegate) => false;
}

final class _Target extends CustomPainter {
  const _Target(this.ink);
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(20, 20);
    final paint = Paint();
    for (final (radius, color) in const [
      (16.0, Color(0xfffa5147)),
      (11.0, Colors.white),
      (6.0, Color(0xfffa5147)),
      (2.0, Colors.white),
    ]) {
      canvas.drawCircle(center, radius, paint..color = color);
    }
    paint
      ..strokeWidth = 3
      ..color = ink;
    canvas.drawLine(center, const Offset(36, 4), paint);
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(29, 10),
        Offset(30, 4),
        Offset(35, 0),
        Offset(35, 5),
        Offset(40, 5),
        Offset(35, 10),
      ], true),
      paint,
    );
  }

  @override
  bool shouldRepaint(_Target oldDelegate) => ink != oldDelegate.ink;
}
