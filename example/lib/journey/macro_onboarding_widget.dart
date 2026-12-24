import 'dart:math' as math;
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'breakfast_scene_widget.dart';
import 'copy.dart';
import 'nutrition_icon_widget.dart';

@immutable
sealed class MacroAppearance {
  const MacroAppearance();
  static const ink = Color(0xff101831);
  static const blue = Color(0xff2252d9);
  static const sky = Color(0xff90baff);

  static BaseThemeData theme(BuildContext context) {
    final base = BaseThemeWidget.of(context);
    return base.brightness == Brightness.dark
        ? BaseDarkThemeData(
            typography: base.typography,
            colors: const BaseDarkColors(
              backgroundPrimary: Color(0xff0b101c),
              backgroundSecondary: Color(0xff1c2333),
              backgroundTertiary: Color(0xff192a4b),
              contentPrimary: Color(0xfffafbff),
              contentSecondary: Color(0xffbdc5d4),
              contentInverse: ink,
              borderOpaque: Color(0xff32394b),
              borderSelected: Color(0xff707e96),
              accent: sky,
            ),
          )
        : BaseLightThemeData(
            typography: base.typography,
            colors: const BaseLightColors(
              backgroundSecondary: Color(0xfff1f4f8),
              backgroundTertiary: Color(0xffeaf0ff),
              contentPrimary: ink,
              contentSecondary: Color(0xff495364),
              borderOpaque: Color(0xffdee4ee),
              borderSelected: Color(0xff78859a),
              accent: blue,
            ),
          );
  }

  static TextStyle type(
    double size,
    double height,
    Color color, {
    FontWeight weight = FontWeight.w400,
  }) => TextStyle(
    fontFamily: weight == FontWeight.w800 ? 'RecipeAction' : 'Inter',
    fontFamilyFallback: const ['Inter'],
    color: color,
    fontSize: size,
    height: height / size,
    fontWeight: weight,
  );
}

final class MacroActionWidget extends StatelessWidget {
  const MacroActionWidget(this.title, {super.key, required this.onPressed});
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: BasePressButtonWidget(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.contentInverse,
          minimumSize: const Size(0, 58),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: MacroAppearance.type(
            18,
            24,
            colors.contentInverse,
            weight: FontWeight.w800,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: Text(title, textAlign: TextAlign.center)),
            const SizedBox(width: 4),
            BaseIconWidget(
              BaseIconData.next,
              size: 32,
              color: colors.contentInverse,
            ),
          ],
        ),
      ),
    );
  }
}

final class MacroWelcomeWidget extends StatelessWidget {
  const MacroWelcomeWidget({
    super.key,
    required this.photograph,
    required this.onStart,
    required this.onAccount,
  });
  final ImageProvider<Object>? photograph;
  final VoidCallback onStart, onAccount;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final theme = MacroAppearance.theme(context);
    final colors = theme.colors;
    final compact = MediaQuery.sizeOf(context).width < 365;
    return BaseThemeWidget(
      data: theme,
      child: BaseScaffoldWidget(
        minimum: const EdgeInsets.fromLTRB(20, 44, 20, 36),
        header: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const MacroRingWidget(size: 32),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'MacroSecret',
                  style: MacroAppearance.type(
                    23,
                    30,
                    colors.contentPrimary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 14),
            AspectRatio(
              aspectRatio: 350 / 318,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (photograph case final image?)
                      BreakfastPhotographWidget(photograph: image)
                    else
                      ColoredBox(
                        color: colors.backgroundTertiary,
                        child: const Center(child: MacroRingWidget(size: 104)),
                      ),
                    const PositionedDirectional(
                      top: 14,
                      start: 14,
                      end: 14,
                      child: MacroMealLabelWidget(breakfast: true),
                    ),
                    const PositionedDirectional(
                      bottom: 14,
                      start: 14,
                      end: 14,
                      child: MacroMealLabelWidget(breakfast: false),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: compact ? 20 : 31),
            Semantics(
              header: true,
              child: Text(
                copy.introduction,
                style: MacroAppearance.type(
                  compact ? 33 : 39,
                  compact ? 38 : 43,
                  colors.contentPrimary,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 23),
            Text(
              copy.description,
              style: MacroAppearance.type(17, 25, colors.contentSecondary),
            ),
          ],
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MacroActionWidget(copy.start, onPressed: onStart),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onAccount,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(
                copy.account,
                textAlign: TextAlign.center,
                style: MacroAppearance.type(
                  16,
                  22,
                  colors.contentPrimary,
                  weight: FontWeight.w700,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class MacroMealLabelWidget extends StatelessWidget {
  const MacroMealLabelWidget({super.key, required this.breakfast});
  final bool breakfast;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return Align(
      alignment: breakfast
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (breakfast)
                const NutritionIconWidget(Icons.local_cafe, size: 23)
              else
                const MacroRingWidget(size: 24, onWhite: true),
              const SizedBox(width: 7),
              Text(
                breakfast ? copy.breakfast : copy.macros,
                style: MacroAppearance.type(
                  breakfast ? 14 : 15,
                  20,
                  MacroAppearance.ink,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class MacroRingWidget extends StatelessWidget {
  const MacroRingWidget({super.key, required this.size, this.onWhite = false});
  final double size;
  final bool onWhite;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MacroRing(
      onWhite
          ? MacroAppearance.blue
          : BaseThemeWidget.of(context).colors.accent,
    ),
  );
}

final class _MacroRing extends CustomPainter {
  const _MacroRing(this.blue);
  final Color blue;
  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    final bounds = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius * .73,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * .51;
    for (final (start, sweep, color) in [
      (94, 174, blue),
      (278, 78, const Color(0xffff614d)),
      (5, 79, const Color(0xff19bd97)),
    ]) {
      canvas.drawArc(
        bounds,
        -start * math.pi / 180,
        -sweep * math.pi / 180,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_MacroRing oldDelegate) => blue != oldDelegate.blue;
}
