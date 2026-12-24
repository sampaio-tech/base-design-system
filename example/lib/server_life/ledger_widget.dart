import 'dart:ui' as ui show FontFeature;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

@immutable
sealed class LedgerPalette {
  const LedgerPalette();
  static const gold = Color(0xffffcf36);
  static const navy = Color(0xff101f2a);
  static BaseThemeData theme(BaseThemeData source) {
    final dark = source.brightness == Brightness.dark;
    final previous = source.colors;
    final colors = BaseColors(
      backgroundPrimary: dark ? const Color(0xff09131b) : Colors.white,
      backgroundSecondary: dark
          ? const Color(0xff1c2b36)
          : const Color(0xffeff3f5),
      backgroundTertiary: dark
          ? const Color(0xff123137)
          : const Color(0xffe3f6f4),
      contentPrimary: dark ? const Color(0xfff7fbff) : navy,
      contentSecondary: dark
          ? const Color(0xffb4c4cd)
          : const Color(0xff4d616e),
      borderOpaque: dark ? const Color(0xff31414a) : const Color(0xffd9e2e7),
      accent: dark ? const Color(0xff70e1db) : const Color(0xff006663),
      warning: dark ? const Color(0xff4c4127) : const Color(0xffffe494),
      borderSelected: dark ? gold : const Color(0xff8c5a00),
      contentDisabled: previous.contentDisabled,
      backgroundInverse: previous.backgroundInverse,
      contentInverse: previous.contentInverse,
      backgroundDisabled: previous.backgroundDisabled,
      positive: previous.positive,
      negative: previous.negative,
      focus: previous.focus,
      overlay: previous.overlay,
    );
    return dark
        ? BaseDarkThemeData(colors: colors, typography: source.typography)
        : BaseLightThemeData(colors: colors, typography: source.typography);
  }

  static TextStyle type(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) => TextStyle(
    fontFamily: weight == FontWeight.w800 ? 'RecipeAction' : 'Inter',
    fontFamilyFallback: const ['Inter'],
    fontFeatures: const [ui.FontFeature.tabularFigures()],
    fontSize: size,
    fontWeight: weight,
    height: 1.24,
    color: color,
  );
}

final class LedgerActionWidget extends StatelessWidget {
  const LedgerActionWidget(
    this.label, {
    super.key,
    required this.onPressed,
    this.save = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool save;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final foreground = onPressed == null
        ? colors.contentSecondary
        : LedgerPalette.navy;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: BasePressButtonWidget(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: LedgerPalette.gold,
          foregroundColor: foreground,
          disabledBackgroundColor: colors.backgroundSecondary,
          disabledForegroundColor: foreground,
          textStyle: LedgerPalette.type(18, weight: FontWeight.w800),
          minimumSize: const Size(0, 58),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (save) ...[
              BaseIconWidget(
                BaseIconData.circleCheckFilled,
                size: 29,
                color: foreground,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
            if (!save)
              BaseIconWidget(BaseIconData.next, size: 33, color: foreground),
          ],
        ),
      ),
    );
  }
}

final class LedgerAmountWidget extends StatelessWidget {
  const LedgerAmountWidget(
    this.label,
    this.amount, {
    super.key,
    this.editing = false,
    this.receipt = false,
  });
  final String label, amount;
  final bool editing, receipt;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: LedgerPalette.type(
                  16,
                  weight: FontWeight.w700,
                  color: colors.contentSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                liveRegion: editing,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        amount,
                        style: LedgerPalette.type(
                          receipt || editing ? 46 : 49,
                          weight: FontWeight.w800,
                          color: colors.contentPrimary,
                        ),
                      ),
                      if (editing) ...[
                        const SizedBox(width: 4),
                        Container(width: 2.5, height: 42, color: colors.accent),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (receipt) const LedgerSpotWidget.receipt(),
      ],
    );
  }
}

final class LedgerLineWidget extends StatelessWidget {
  const LedgerLineWidget(
    this.label,
    this.amount, {
    super.key,
    this.leading,
    this.onTap,
    this.selected,
    this.emphasis = false,
  });
  final String label, amount;
  final Widget? leading;
  final VoidCallback? onTap;
  final bool? selected;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final active = selected == true;
    final interactive = selected != null;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration;
    final boldLabel =
        active ||
        (onTap != null && !interactive) ||
        leading is! LedgerSpotWidget;
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)],
        Flexible(
          child: Text(
            label,
            style: LedgerPalette.type(
              emphasis ? 18 : 16,
              weight: emphasis
                  ? FontWeight.w800
                  : boldLabel
                  ? FontWeight.w700
                  : FontWeight.w400,
              color: colors.contentPrimary,
            ),
          ),
        ),
        if (interactive)
          BaseSelectionMotionWidget(
            selected: active,
            child: BaseIconWidget(
              BaseIconData.circleCheckFilled,
              size: 22,
              color: colors.accent,
            ),
          ),
      ],
    );
    final value = Text(
      amount,
      textAlign: TextAlign.end,
      style: LedgerPalette.type(
        emphasis
            ? 21
            : boldLabel && !interactive
            ? 18
            : 16,
        weight: emphasis || active ? FontWeight.w800 : FontWeight.w700,
        color: emphasis ? colors.accent : colors.contentPrimary,
      ),
    );
    final stack =
        MediaQuery.sizeOf(context).width < 365 ||
        MediaQuery.textScalerOf(context).scale(16) > 18 ||
        amount.length > 13;
    return MergeSemantics(
      child: Semantics(
        button: onTap == null ? null : true,
        inMutuallyExclusiveGroup: interactive,
        selected: selected,
        checked: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            constraints: BoxConstraints(minHeight: interactive ? 56 : 48),
            alignment: AlignmentDirectional.centerStart,
            padding: EdgeInsets.symmetric(
              horizontal: interactive ? 3 : 0,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: active ? colors.backgroundTertiary : Colors.transparent,
              border: interactive
                  ? Border.all(
                      width: 2,
                      color: active ? colors.accent : Colors.transparent,
                    )
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: stack
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [title, value],
                        )
                      : Row(
                          children: [
                            Expanded(child: title),
                            const SizedBox(width: 4),
                            value,
                          ],
                        ),
                ),
                if (onTap != null && !interactive)
                  const BaseIconWidget(BaseIconData.following, size: 26),
                if (interactive) const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class LedgerSpotWidget extends StatelessWidget {
  const LedgerSpotWidget.cash({super.key}) : _painter = const _Cash();
  const LedgerSpotWidget.card({super.key}) : _painter = const _Card();
  const LedgerSpotWidget.team({super.key}) : _painter = const _Team();
  const LedgerSpotWidget.receipt({super.key}) : _painter = const _Receipt();
  const LedgerSpotWidget.wage({super.key}) : _painter = const _Wage();
  const LedgerSpotWidget.venue({super.key}) : _painter = const _Venue();
  const LedgerSpotWidget.goal({super.key}) : _painter = const _Goal();
  final _Mark _painter;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _painter,
    size: Size.square(_painter is _Receipt ? 70 : 32),
  );
}

sealed class _Mark extends CustomPainter {
  const _Mark();
  @override
  bool shouldRepaint(_Mark oldDelegate) =>
      oldDelegate.runtimeType != runtimeType;
  void shape(
    Canvas canvas,
    Color color,
    double left,
    double top,
    double width,
    double height,
    double radius,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, width, height),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  void coin(
    Canvas canvas,
    Offset center,
    double radius,
    Color fill,
    Color ink,
  ) {
    canvas.drawCircle(center, radius, Paint()..color = fill);
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: r'$',
        style: LedgerPalette.type(
          radius * 1.3,
          weight: FontWeight.w800,
          color: ink,
        ),
      ),
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }
}

final class _Cash extends _Mark {
  const _Cash();
  @override
  void paint(Canvas canvas, Size size) {
    shape(canvas, const Color(0xff138967), 1, 8, 28, 19, 4);
    shape(canvas, const Color(0xff54d9a3), 3, 5, 28, 19, 4);
    coin(
      canvas,
      const Offset(17, 14.5),
      6,
      const Color(0xff075442),
      Colors.white,
    );
    for (final position in [7.0, 27.0]) {
      canvas.drawCircle(
        Offset(position, 14.5),
        1.4,
        Paint()..color = const Color(0xff075442),
      );
    }
  }
}

final class _Card extends _Mark {
  const _Card();
  @override
  void paint(Canvas canvas, Size size) {
    shape(canvas, const Color(0xff7d70f9), 1, 6, 30, 21, 4);
    shape(canvas, const Color(0xff29245c), 1, 10, 30, 5, 0);
    shape(canvas, LedgerPalette.gold, 5, 19, 7, 4, 1);
    shape(canvas, Colors.white, 19, 20, 8, 2, 1);
  }
}

final class _Team extends _Mark {
  const _Team();
  @override
  void paint(Canvas canvas, Size size) {
    const peach = Color(0xfffa9c71), red = Color(0xffe45139);
    shape(canvas, peach, 17, 2, 10, 10, 5);
    shape(canvas, peach, 13, 14, 18, 10, 5);
    shape(canvas, red, 6, 5, 10, 10, 5);
    shape(canvas, red, 2, 17, 18, 10, 5);
    shape(canvas, Colors.white, 17, 16, 15, 15, 8);
    shape(canvas, LedgerPalette.navy, 18, 17, 13, 13, 7);
    shape(canvas, Colors.white, 21, 23, 7, 1.5, 1);
  }
}

final class _Receipt extends _Mark {
  const _Receipt();
  @override
  void paint(Canvas canvas, Size size) {
    shape(canvas, const Color(0xffb6dde3), 5, 5, 48, 58, 6);
    for (final top in [18.0, 28.0, 38.0]) {
      shape(
        canvas,
        const Color(0xff24606f),
        14,
        top,
        top == 38 ? 16 : 27,
        3,
        1.5,
      );
    }
    shape(canvas, const Color(0xffc88712), 33, 32, 37, 38, 19);
    coin(
      canvas,
      const Offset(51, 49),
      18,
      LedgerPalette.gold,
      LedgerPalette.navy,
    );
  }
}

final class _Wage extends _Mark {
  const _Wage();
  @override
  void paint(Canvas canvas, Size size) {
    shape(canvas, const Color(0xff4ec6f0), 3, 3, 26, 26, 13);
    shape(canvas, const Color(0xffc3f2ff), 6, 6, 20, 20, 10);
    shape(canvas, LedgerPalette.navy, 15, 9, 2.5, 8, 1);
    canvas.drawLine(
      const Offset(16, 16),
      const Offset(21, 19),
      Paint()
        ..color = LedgerPalette.navy
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }
}

final class _Venue extends _Mark {
  const _Venue();
  @override
  void paint(Canvas canvas, Size size) {
    const amber = Color(0xffef8a28);
    shape(canvas, amber, 19, 13, 13, 11, 5);
    shape(canvas, Colors.white, 22, 16, 7, 5, 3);
    shape(canvas, amber, 1, 11, 26, 16, 8);
    shape(canvas, LedgerPalette.gold, 1, 11, 26, 5, 2);
    for (final left in [9.0, 16.0]) {
      shape(canvas, Colors.blueGrey, left, 2, 2, 6, 1);
    }
    shape(canvas, Colors.blueGrey, 1, 29, 27, 2, 1);
  }
}

final class _Goal extends _Mark {
  const _Goal();
  @override
  void paint(Canvas canvas, Size size) {
    const red = Color(0xffef6060);
    shape(canvas, red, 2, 4, 26, 26, 13);
    shape(canvas, Colors.white, 6, 8, 18, 18, 9);
    shape(canvas, red, 10, 12, 10, 10, 5);
    canvas.drawLine(
      const Offset(15, 17),
      const Offset(28, 4),
      Paint()
        ..color = Colors.blueGrey
        ..strokeWidth = 3,
    );
    shape(canvas, Colors.blueGrey, 23, 1, 8, 8, 1);
  }
}
