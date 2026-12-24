part of 'health_flow_widget.dart';

@immutable
final class HealthPalette {
  const HealthPalette(this.dark);
  factory HealthPalette.of(BuildContext context) =>
      HealthPalette(Theme.of(context).brightness == Brightness.dark);
  final bool dark;
  Color get ink => dark ? const Color(0xfffafafb) : const Color(0xff101114);
  Color get secondary =>
      dark ? const Color(0xffbabdc2) : const Color(0xff555a60);
  Color get surface => dark ? const Color(0xff222427) : const Color(0xfff3f4f6);
  Color get track => dark ? const Color(0xff3e4146) : const Color(0xffe1e3e6);
  Color get action => dark ? const Color(0xffff8874) : const Color(0xffc73622);
  Color get onAction => dark ? const Color(0xff260f0b) : Colors.white;
  List<Color> get nutrients => dark
      ? const [Color(0xff639cff), Color(0xff35cf89), Color(0xffffa342)]
      : const [Color(0xff2166ec), Color(0xff008458), Color(0xffd86a00)];
}

bool stacked(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ||
    MediaQuery.textScalerOf(context).scale(16) > 17;

final class HealthTextWidget extends StatelessWidget {
  const HealthTextWidget(
    this.value, {
    super.key,
    this.size = 16,
    this.heavy = false,
    this.secondary = false,
    this.color,
    this.center = false,
  });
  final String value;
  final double size;
  final bool heavy, secondary, center;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    return Text(
      value,
      textAlign: center ? TextAlign.center : null,
      style: TextStyle(
        fontFamily: heavy ? 'RecipeAction' : 'Inter',
        fontWeight: heavy
            ? FontWeight.w800
            : secondary
            ? FontWeight.w400
            : FontWeight.w700,
        fontSize: size,
        height: 1.2,
        letterSpacing: 0,
        color: color ?? (secondary ? palette.secondary : palette.ink),
      ),
    );
  }
}

final class HealthActionWidget extends StatelessWidget {
  const HealthActionWidget(
    this.title,
    this.onPressed, {
    super.key,
    this.primary = false,
    this.plus = false,
  });
  final String title;
  final VoidCallback? onPressed;
  final bool primary, plus;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final color = onPressed == null
        ? palette.secondary
        : primary
        ? palette.onAction
        : palette.ink;
    return BasePressButtonWidget(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 58),
        backgroundColor: primary ? palette.action : palette.surface,
        foregroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (plus) ...[
            BaseIconWidget(BaseIconData.plus, color: color, size: 28),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: HealthTextWidget(
              title,
              size: 18,
              heavy: true,
              center: true,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

final class HealthSpotWidget extends StatelessWidget {
  const HealthSpotWidget(
    this.icon, {
    super.key,
    required this.vivid,
    this.size = 28,
  });
  final BaseIconData icon;
  final bool vivid;
  final double size;
  @override
  Widget build(BuildContext context) {
    final colors = HealthPalette.of(context);
    if (!vivid && icon != BaseIconData.fitness) {
      return BaseIconWidget(icon, size: size * .8);
    }
    if (icon == BaseIconData.book) {
      return BaseIllustrationWidget(
        BaseIllustrationData.coffee,
        size: size + 6,
      );
    }
    final drawing = switch (icon) {
      BaseIconData.nutrition => Illustration.bowl.markup,
      BaseIconData.flame => Illustration.fire.markup,
      BaseIconData.moon =>
        '<path fill="#8654ef" d="M20 4A20 20 0 1 0 44 30Q17 36 20 4"/><path fill="#ffb519" d="M34 2l3 9 9 3-9 3-3 9-3-9-9-3 9-3Z"/>',
      BaseIconData.heart =>
        '<path fill="#ed3855" d="M24 44L5 25C-9 6 15-3 24 11 33-3 57 6 43 25Z"/><path stroke="white" stroke-width="3" fill="none" d="M6 22h10l3-7 6 15 4-8h13"/>',
      BaseIconData.camera =>
        '<rect fill="#2048bd" x="12" y="4" width="24" height="18" rx="5"/><rect fill="#377cf8" x="1" y="9" width="46" height="34" rx="7"/><circle fill="#edf6ff" cx="24" cy="26" r="13"/><circle fill="#112752" cx="24" cy="26" r="8"/><circle fill="white" cx="27" cy="23" r="2"/>',
      BaseIconData.star =>
        '<path fill="#efa009" d="M24 0L31 16 48 18 35 29 39 46 24 37 9 46 13 29 0 18 17 16Z"/>',
      BaseIconData.chart =>
        '<rect x="3" y="21" width="11" height="23" rx="5" fill="#438aff"/><rect x="19" y="3" width="11" height="41" rx="5" fill="#22b983"/><rect x="35" y="13" width="11" height="31" rx="5" fill="#ff9030"/>',
      BaseIconData.fitness =>
        '<path fill="#377cf8" d="M4 11L14 18 21 12 33 24 46 30V38H1Z"/><path stroke="white" stroke-width="3" d="M1 33H46M16 22l6-6M22 26l6-6"/>',
      _ => null,
    };
    if (drawing == null) {
      return BaseIconWidget(
        icon,
        size: size,
        color: icon == BaseIconData.microphone
            ? const Color(0xff9865ef)
            : colors.nutrients.last,
      );
    }
    return SvgPicture.string(
      drawing.startsWith('<svg')
          ? drawing
          : '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">$drawing</svg>',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: vivid ? null : ColorFilter.mode(colors.ink, BlendMode.srcIn),
    );
  }
}

final class HealthRowWidget extends StatelessWidget {
  const HealthRowWidget(
    this.title,
    this.subtitle,
    this.icon, {
    super.key,
    required this.vivid,
    this.trailing,
    this.onTap,
  });
  final String title, subtitle;
  final BaseIconData icon;
  final bool vivid;
  final String? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final palette = HealthPalette.of(context);
    final value = trailing;
    final amount = HealthTextWidget(
      value ?? '',
      size: onTap == null ? 22 : 15,
      heavy: onTap == null,
    );
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: palette.surface,
              child: HealthSpotWidget(icon, vivid: vivid),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HealthTextWidget(title),
                    const SizedBox(height: 3),
                    HealthTextWidget(subtitle, size: 13, secondary: true),
                    if (value != null && stacked(context)) amount,
                  ],
                ),
              ),
            ),
            if (value != null && !stacked(context)) amount,
            if (onTap != null)
              BaseIconWidget(BaseIconData.following, color: palette.secondary),
          ],
        ),
      ),
    );
  }
}

final class HealthRingWidget extends StatelessWidget {
  const HealthRingWidget({super.key, this.total});
  final Nutrition? total;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    final palette = HealthPalette.of(context);
    final value = total;
    final label = value == null ? copy('activity', 'atividade') : 'kcal';
    final number = value == null ? '82' : copy.number(value.calories);
    return Semantics(
      label: '$number $label',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _RingPainter(palette, value),
        child: SizedBox.square(
          dimension: 136,
          child: Center(
            child: SizedBox(
              width: 98,
              height: 92,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HealthTextWidget(
                      number,
                      size: value == null ? 40 : 34,
                      heavy: true,
                    ),
                    HealthTextWidget(label, size: 13, secondary: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _RingPainter extends CustomPainter {
  const _RingPainter(this.palette, this.total);
  final HealthPalette palette;
  final Nutrition? total;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(8);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..color = palette.track;
    canvas.drawOval(bounds, paint);
    final weights = total?.energy ?? const [82.0];
    final sum = total == null ? 100.0 : weights.reduce((a, b) => a + b);
    if (sum <= 0) return;
    var angle = -math.pi / 2;
    for (final (index, weight) in weights.indexed) {
      final sweep = 2 * math.pi * weight / sum;
      paint.color = palette.nutrients[index];
      if (sweep > .03) canvas.drawArc(bounds, angle, sweep - .03, false, paint);
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      palette.dark != oldDelegate.palette.dark || total != oldDelegate.total;
}
