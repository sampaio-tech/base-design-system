part of 'coral_flow_widget.dart';

@immutable
final class CoralColors {
  const CoralColors(this.dark);
  factory CoralColors.of(BuildContext context) =>
      CoralColors(Palette.of(context).dark);
  final bool dark;
  static const onAction = Color(0xff25100e);
  Color get primary => dark ? const Color(0xffff8979) : const Color(0xffff705d);
  Color get accent => dark ? primary : const Color(0xffb62e21);
  Color get tint => dark ? const Color(0xff462522) : const Color(0xffffebe6);
  List<Color> get nutrients => dark
      ? const [Color(0xff69a1ff), Color(0xff53d49a), Color(0xffffaf48)]
      : const [Color(0xff2668f3), Color(0xff008654), Color(0xffd87800)];
}

final class CoralActionWidget extends StatelessWidget {
  const CoralActionWidget(this.title, this.action, {super.key});
  final String title;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => BasePressButtonWidget(
    onPressed: action,
    style: FilledButton.styleFrom(
      backgroundColor: CoralColors.of(context).primary,
      minimumSize: const Size(double.infinity, 58),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    child: HealthTextWidget(
      title,
      heavy: true,
      size: 18,
      center: true,
      color: action == null ? Palette.of(context).sub : CoralColors.onAction,
    ),
  );
}

final class CoralFooterWidget extends StatelessWidget {
  const CoralFooterWidget(
    this.title,
    this.action, {
    super.key,
    this.secondary,
    this.alternative,
  });
  final String title;
  final VoidCallback? action, alternative;
  final String? secondary;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CoralActionWidget(title, action, key: const ValueKey('coral/primary')),
        if (secondary != null)
          TapWidget(
            LabelWidget(secondary!, color: CoralColors.of(context).accent),
            alternative,
          ),
      ],
    ),
  );
}

final class CoralHeaderWidget extends StatelessWidget {
  const CoralHeaderWidget(
    this.title,
    this.back, {
    super.key,
    this.close,
    this.calendar,
  });
  final String title;
  final VoidCallback back;
  final VoidCallback? close, calendar;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Row(
      children: [
        ControlWidget(
          BaseIconData.arrowLeft,
          MaterialLocalizations.of(context).backButtonTooltip,
          back,
          key: const ValueKey('coral/back'),
        ),
        Expanded(
          child: HealthTextWidget(title, center: true, heavy: true, size: 19),
        ),
        if (calendar != null)
          ControlWidget(
            BaseIconData.calendar,
            Copy.of(context).calendar,
            calendar!,
          )
        else if (close != null)
          ControlWidget(
            BaseIconData.delete,
            MaterialLocalizations.of(context).closeButtonTooltip,
            close!,
            key: const ValueKey('coral/close'),
          ),
      ],
    ),
  );
}

final class CoralArtWidget extends StatelessWidget {
  const CoralArtWidget(this.food, {super.key, this.size = 32});
  final Food food;
  final double size;
  static const pancakes =
      '<ellipse cx="24" cy="34" rx="21" ry="10" fill="#aa461d"/><ellipse cx="23" cy="31" rx="21" ry="9" fill="#ffb748"/><ellipse cx="24" cy="27" rx="21" ry="10" fill="#aa461d"/><ellipse cx="23" cy="24" rx="21" ry="9" fill="#ffb748"/><ellipse cx="24" cy="20" rx="21" ry="10" fill="#aa461d"/><ellipse cx="23" cy="17" rx="21" ry="9" fill="#ffb748"/><path d="M33 15l4 12M12 16l6 7" stroke="#db741e" stroke-width="5"/><circle cx="19" cy="13" r="7" fill="#ee3936"/><circle cx="29" cy="10" r="6" fill="#212c44"/><ellipse cx="14" cy="8" rx="6" ry="3" fill="#108058"/>';
  static const yogurt =
      '<rect x="9" y="12" width="30" height="31" rx="7" fill="#76c5ff"/><rect x="7" y="14" width="34" height="18" rx="3" fill="#286cff"/><ellipse cx="24" cy="14" rx="18" ry="5" fill="#dceaff"/><path d="M28 14L36 3" stroke="#23314a" stroke-linecap="round" stroke-width="5"/><ellipse cx="24" cy="24" rx="6" ry="5" fill="white"/>';
  static const chicken =
      '<g transform="rotate(-42 24 24)"><path d="M5 24H18" stroke="#f6ba60" stroke-width="7"/><circle cx="5" cy="21" r="4" fill="#f6ba60"/><circle cx="5" cy="27" r="4" fill="#f6ba60"/><ellipse cx="30" cy="24" rx="17" ry="14" fill="#ac481f"/><ellipse cx="30" cy="22" rx="16" ry="12" fill="#ea792b"/><path d="M25 15l4 13M33 15l4 13" stroke="#9b3f17" stroke-width="3"/></g>';
  @override
  Widget build(BuildContext context) {
    final drawing = food == CoralSession.pancakes
        ? pancakes
        : food == CoralSession.yogurt
        ? yogurt
        : food == CoralSession.chicken
        ? chicken
        : null;
    if (drawing == null) return SpotWidget(food.icon, size: size);
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">$drawing</svg>',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

final class CoralBannerWidget extends StatelessWidget {
  const CoralBannerWidget({
    super.key,
    required this.food,
    this.welcome = false,
    this.calories,
  });
  final Food food;
  final bool welcome;
  final String? calories;
  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final compact = narrow(context);
    final size = welcome ? 174.0 : 98.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: ColoredBox(
        color: const Color(0xffffdfd6),
        child: SizedBox(
          height: welcome ? 286 : 150,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned(
                left: -110,
                bottom: -178,
                child: CircleAvatar(
                  radius: 155,
                  backgroundColor: Color(0xffff9889),
                ),
              ),
              const Positioned(
                right: -115,
                top: -132,
                child: CircleAvatar(
                  radius: 119,
                  backgroundColor: Color(0xffffc6ba),
                ),
              ),
              const Positioned(
                right: 0,
                bottom: 0,
                width: 169,
                height: 80,
                child: ColoredBox(color: Color(0xfff0d1c9)),
              ),
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xfff8f5f3), width: 7),
                  boxShadow: const [
                    BoxShadow(color: Color(0x36a06655), offset: Offset(2, 5)),
                  ],
                ),
                child: CoralArtWidget(food, size: size * .67),
              ),
              if (!compact && (welcome || food == CoralSession.yogurt))
                PositionedDirectional(
                  start: 13,
                  top: 11,
                  child: CoralTagWidget(
                    welcome
                        ? copy.meal(const Breakfast())
                        : copy('4:30 pm', '16h30'),
                    welcome ? Illustration.cup : Illustration.journal,
                    -.11,
                  ),
                ),
              if (!compact)
                PositionedDirectional(
                  end: 13,
                  bottom: 12,
                  child: CoralTagWidget(
                    welcome ? copy('View macros', 'Ver macros') : calories!,
                    welcome ? Illustration.chartRing : Illustration.fire,
                    .09,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class CoralTagWidget extends StatelessWidget {
  const CoralTagWidget(this.title, this.art, this.angle, {super.key});
  final String title;
  final Illustration art;
  final double angle;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpotWidget(art, size: 20),
          const SizedBox(width: 5),
          LabelWidget(title, size: 13, color: CoralColors.onAction),
        ],
      ),
    ),
  );
}
