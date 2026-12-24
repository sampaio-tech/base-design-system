part of 'macros_flow_widget.dart';

@immutable
final class Palette {
  const Palette(this.dark);
  factory Palette.of(BuildContext context) =>
      Palette(Theme.of(context).brightness == Brightness.dark);
  final bool dark;
  Color get ink => dark ? Colors.white : const Color(0xff101010);
  Color get sub => dark ? const Color(0xffbebec2) : const Color(0xff55565a);
  Color get fill => dark ? const Color(0xff1f1f1f) : const Color(0xfff3f3f3);
  Color get divider => dark ? const Color(0xff363638) : const Color(0xffdedfe0);
  Color get coral => dark ? const Color(0xffff7966) : const Color(0xffca3726);
  Color get green => dark ? const Color(0xff60d9c2) : const Color(0xff006953);
  Color get soft => dark ? const Color(0xff10352d) : const Color(0xffddf6ec);
  Color get blush => dark ? const Color(0xff432222) : const Color(0xffffe8e3);
  Color get onAction => dark ? const Color(0xff111111) : Colors.white;
  List<Color> get macros => dark
      ? const [Color(0xffff769d), Color(0xff72acff), Color(0xffffc24a)]
      : const [Color(0xffd63164), Color(0xff266bce), Color(0xffb67500)];
  List<Color> get tracks => dark
      ? const [Color(0xff59313e), Color(0xff263f64), Color(0xff5a431f)]
      : const [Color(0xfff9d3df), Color(0xffc7dcf8), Color(0xfff9e2b9)];
}

Duration motion(BuildContext context) => MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 180);
bool narrow(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 370 ||
    MediaQuery.textScalerOf(context).scale(16) > 18;
TextStyle type(double size, Color color, bool bold) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
  color: color,
  height: 1.2,
  letterSpacing: 0,
);

final class LabelWidget extends StatelessWidget {
  const LabelWidget(
    this.text, {
    super.key,
    this.size = 16,
    this.bold = true,
    this.color,
    this.center = false,
  });
  final String text;
  final double size;
  final Color? color;
  final bool bold, center;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: center ? TextAlign.center : TextAlign.start,
    style: type(size, color ?? Palette.of(context).ink, bold),
  );
}

final class SpotWidget extends StatelessWidget {
  const SpotWidget(this.art, {super.key, this.size = 44, this.color});
  final Illustration art;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => SvgPicture.string(
    art.markup,
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: color == null
        ? null
        : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}

final class TapWidget extends StatelessWidget {
  const TapWidget(
    this.child,
    this.action, {
    super.key,
    this.label,
    this.fill,
    this.radius = 12,
    this.selected,
  });
  final Widget child;
  final VoidCallback? action;
  final String? label;
  final Color? fill;
  final double radius;
  final bool? selected;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    selected: selected,
    child: BasePressButtonWidget(
      onPressed: action,
      style: FilledButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: fill ?? Colors.transparent,
        foregroundColor: Palette.of(context).ink,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      child: child,
    ),
  );
}

final class ActionWidget extends StatelessWidget {
  const ActionWidget(
    this.text,
    this.action, {
    super.key,
    this.secondary = false,
    this.goal = false,
  });
  final String text;
  final VoidCallback? action;
  final bool secondary, goal;
  @override
  Widget build(BuildContext context) {
    final colors = Palette.of(context);
    return SizedBox(
      width: double.infinity,
      child: TapWidget(
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Center(
              child: LabelWidget(
                text,
                size: 17,
                color: secondary || action == null
                    ? colors.ink
                    : colors.onAction,
                center: true,
              ),
            ),
          ),
        ),
        action,
        fill: secondary
            ? colors.fill
            : goal
            ? colors.green
            : colors.coral,
      ),
    );
  }
}

final class ControlWidget extends StatelessWidget {
  const ControlWidget(
    this.icon,
    this.label,
    this.action, {
    super.key,
    this.size = 26,
    this.background,
    this.color,
    this.diameter = 40,
  });
  final BaseIconData icon;
  final String label;
  final VoidCallback action;
  final double size, diameter;
  final Color? background, color;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: TapWidget(
      Container(
        alignment: Alignment.center,
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: BaseIconWidget(icon, size: size, color: color),
      ),
      action,
      label: label,
      radius: 24,
    ),
  );
}

final class AddWidget extends StatelessWidget {
  const AddWidget(this.label, this.action, {super.key, this.soft = false});
  final String label;
  final VoidCallback action;
  final bool soft;
  @override
  Widget build(BuildContext context) {
    final colors = Palette.of(context);
    return ControlWidget(
      BaseIconData.plus,
      label,
      action,
      size: soft ? 29 : 32,
      diameter: soft ? 38 : 40,
      background: soft ? colors.blush : colors.coral,
      color: soft ? colors.coral : colors.onAction,
    );
  }
}

final class DotWidget extends StatelessWidget {
  const DotWidget(this.index, {super.key});
  final int index;
  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Palette.of(context).macros[index],
    ),
  );
}

final class RuleWidget extends StatelessWidget {
  const RuleWidget({
    super.key,
    this.thick = false,
    this.start = 0,
    this.end = 0,
  });
  final bool thick;
  final double start, end;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: start, end: end),
    child: Container(
      height: thick ? 8 : 1,
      color: thick ? Palette.of(context).fill : Palette.of(context).divider,
    ),
  );
}

final class RingWidget extends StatelessWidget {
  const RingWidget(
    this.values,
    this.size,
    this.stroke, {
    super.key,
    this.child,
  });
  final List<double> values;
  final double size, stroke;
  final Widget? child;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _RingPainter(values, Palette.of(context).macros, stroke),
      child: child,
    ),
  );
}

final class _RingPainter extends CustomPainter {
  const _RingPainter(this.values, this.colors, this.stroke);
  final List<double> values;
  final List<Color> colors;
  final double stroke;
  @override
  void paint(Canvas canvas, Size size) {
    final sum = values.reduce((a, b) => a + b);
    if (sum == 0) return;
    double start = -pi / 2;
    for (final (index, value) in values.indexed) {
      final angle = value * 2 * pi / sum;
      if (angle > 0) {
        canvas.drawArc(
          (Offset.zero & size).deflate(stroke / 2),
          start + .026,
          max(.001, angle - .052),
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..color = colors[index],
        );
      }
      start += angle;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      !listEquals(old.values, values) ||
      !listEquals(old.colors, colors) ||
      stroke != old.stroke;
}

final class DockWidget extends StatelessWidget {
  const DockWidget(this.selected, this.choose, {super.key});
  final MacrosStage selected;
  final ValueChanged<MacrosStage?> choose;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const RuleWidget(),
        Row(
          children: [
            for (final (stage, icon, art, label)
                in <(MacrosStage?, BaseIconData?, Illustration?, String)>[
                  (
                    const Profile(),
                    BaseIconData.person,
                    Illustration.userSolid,
                    copy('Profile', 'Perfil'),
                  ),
                  (
                    const DailyGoals(),
                    null,
                    Illustration.chartSolid,
                    copy('Goals', 'Metas'),
                  ),
                  (
                    const Diary(),
                    BaseIconData.book,
                    Illustration.journal,
                    copy('Diary', 'Diário'),
                  ),
                  (
                    null,
                    BaseIconData.settings,
                    null,
                    copy('Settings', 'Ajustes'),
                  ),
                ])
              Expanded(
                child: DockItemWidget(
                  icon,
                  art,
                  label,
                  selected == stage ||
                      selected is MealGoals && stage is DailyGoals,
                  () => choose(stage),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

final class DockItemWidget extends StatelessWidget {
  const DockItemWidget(
    this.icon,
    this.art,
    this.label,
    this.active,
    this.action, {
    super.key,
  });
  final BaseIconData? icon;
  final Illustration? art;
  final String label;
  final bool active;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) {
    final colors = Palette.of(context);
    final color = active ? colors.ink : colors.sub;
    return TapWidget(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: motion(context),
              child: active || icon == null
                  ? SpotWidget(
                      active ? art! : Illustration.chartRing,
                      size: 25,
                      color: color,
                      key: ValueKey(active),
                    )
                  : BaseIconWidget(icon!, color: color, size: 25),
            ),
            const SizedBox(height: 5),
            LabelWidget(
              label,
              size: 12,
              bold: active,
              color: color,
              center: true,
            ),
          ],
        ),
      ),
      action,
      selected: active,
    );
  }
}
