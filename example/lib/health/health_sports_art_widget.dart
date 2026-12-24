part of 'health_flow_widget.dart';

const _runner =
    '<circle cx="100" cy="20" r="13"/>'
    '<path stroke-linejoin="round" stroke-linecap="round" fill="none" '
    'stroke-width="11" d="M36 59L59 40 91 50 107 73 133 63"/>'
    '<path stroke-linecap="round" stroke-width="20" d="M88 50L65 84"/>'
    '<path stroke-linejoin="round" stroke-linecap="round" fill="none" '
    'stroke-width="14" d="M0 108L33 115 65 84 101 91 116 127"/>';

final class HealthSportIconWidget extends StatelessWidget {
  const HealthSportIconWidget(
    this.icon, {
    super.key,
    required this.vivid,
    this.color,
  });
  final BaseIconData icon;
  final bool vivid;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? HealthPalette.of(context).ink;
    if (icon == BaseIconData.flame) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 26">'
        '<path fill="#ffac00" d="M13 0L2 15H10L8 26 22 10H14L18 0Z"/>'
        '<path fill="#ef6715" d="M10 15L8 26 22 10Z"/></svg>',
        colorFilter: vivid ? null : ColorFilter.mode(ink, BlendMode.srcIn),
        width: 24,
        height: 26,
        excludeFromSemantics: true,
      );
    }
    if (!vivid && icon == BaseIconData.fitness) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-10 0 155 140">'
        '<g stroke="black">$_runner</g></svg>',
        colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
        width: 28,
        height: 26,
        excludeFromSemantics: true,
      );
    }
    if (vivid && icon == BaseIconData.target) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 28 28">'
        '<circle cx="12" cy="16" r="11" fill="#ef3145"/>'
        '<circle cx="12" cy="16" r="7" fill="white"/>'
        '<circle cx="12" cy="16" r="4" fill="#ef3145"/>'
        '<path stroke="#101114" stroke-width="2" d="M12 16L23 5"/>'
        '<path fill="#2166ec" d="M18 10V5L24 1V5L28 7L22 10Z"/></svg>',
        width: 26,
        height: 26,
        excludeFromSemantics: true,
      );
    }
    if (vivid && icon == BaseIconData.checklist) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 26">'
        '<rect x="3" y="1" width="18" height="24" rx="3" fill="#79c9ff"/>'
        '<path fill="#2867da" d="M14 1L21 8H14Z"/>'
        '<path stroke="#101114" stroke-width="1.5" d="M7 11H17M7 15H15M7 19H13"/></svg>',
        width: 24,
        height: 26,
        excludeFromSemantics: true,
      );
    }
    if (vivid) return HealthSpotWidget(icon, vivid: true, size: 24);
    return BaseIconWidget(icon, color: ink, size: 24);
  }
}

final class HealthMedalWidget extends StatelessWidget {
  const HealthMedalWidget(this.index, {super.key, this.size = 86});
  final int index;
  final double size;
  static const _colors = [
    'ffbb39',
    '79caff',
    '68d4a2',
    'caa6ff',
    'ff9563',
    'ffe377',
  ];
  static const _icons = [
    BaseIconData.star,
    BaseIconData.fitness,
    BaseIconData.flame,
    BaseIconData.moon,
    BaseIconData.heart,
    BaseIconData.nutrition,
  ];
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.string(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 86 86">'
            '<path fill="#3378ff" d="M8 2H31L52 38H30Z"/>'
            '<path fill="#1547ad" d="M55 2H78L56 38H33Z"/>'
            '<circle cx="43" cy="53" r="31" fill="#${_colors[index]}"/>'
            '<circle cx="43" cy="53" r="26" fill="none" stroke="#101114" stroke-opacity=".26" stroke-width="2"/>'
            '<path d="M24 31Q34 22 48 24" fill="none" stroke="white" stroke-width="2"/></svg>',
            width: size,
            height: size,
          ),
          Transform.translate(
            offset: Offset(0, size * .116),
            child: Transform.scale(
              scale: size / 67,
              child: HealthSportIconWidget(
                _icons[index],
                vivid: false,
                color: const Color(0xff0a1321),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

final class HealthRunnerWidget extends StatelessWidget {
  const HealthRunnerWidget({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final copy = HealthCopy.of(context);
    const ink = Color(0xff0a1321);
    return ClipRRect(
      borderRadius: BorderRadius.circular(21),
      child: ColoredBox(
        color: const Color(0xffcbe6ff),
        child: Stack(
          children: [
            PositionedDirectional(
              bottom: 0,
              end: 0,
              width: stacked(context) ? 109 : 208,
              child: SvgPicture.string(
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 208 158">'
                '<path fill="#2166ec" d="M0 158L208 24V158Z"/>'
                '<path fill="#0047cf" d="M31 158L208 72V158Z"/>'
                '<path stroke="white" stroke-width="3" d="M26 96H64M10 106H51M0 116H38"/>'
                '<g transform="translate(43 12) scale(1.12)" stroke="#0a1321" fill="#0a1321">$_runner</g></svg>',
                excludeFromSemantics: true,
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(17, 16, 0, 16),
              child: FractionallySizedBox(
                widthFactor: stacked(context) ? .59 : .48,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HealthTextWidget(
                      copy('Outdoor\nrun', 'Corrida\nao ar livre'),
                      size: 24,
                      heavy: true,
                      color: ink,
                    ),
                    const SizedBox(height: 16),
                    BasePressButtonWidget(
                      key: const ValueKey('health/start-workout'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(112, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        backgroundColor: ink,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onPressed,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: HealthTextWidget(
                              copy('Start', 'Iniciar'),
                              heavy: true,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const BaseIconWidget(
                            BaseIconData.arrowRight,
                            size: 18,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
