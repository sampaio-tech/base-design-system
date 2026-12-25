import 'package:flutter/material.dart';
import 'gym_media_widget.dart';

final class TrainingBannerWidget extends StatelessWidget {
  final (Color, Color)? palette;
  final Widget? centerArtwork;
  const TrainingBannerWidget({
    this.palette,
    this.centerArtwork,
    super.key,
    required this.center,
    required this.first,
    required this.last,
    required this.firstTitle,
    required this.lastTitle,
  });
  final IconData center, first, last;
  final String firstTitle, lastTitle;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: AspectRatio(
      aspectRatio: 350 / 145,
      child: FittedBox(
        child: MediaQuery.withNoTextScaling(
          child: SizedBox(
            width: 350,
            height: 145,
            child: Stack(
              children: [
                if (palette != null)
                  Positioned.fill(child: ColoredBox(color: palette!.$2)),
                if (palette != null)
                  PositionedDirectional(
                    start: -155,
                    top: -16,
                    child: Container(
                      width: 350,
                      height: 350,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette!.$1,
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          color: palette?.$1 ?? const Color(0xff6d9ef7),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: palette?.$2 ?? const Color(0xffd9e9ff),
                        ),
                      ),
                    ],
                  ),
                PositionedDirectional(
                  start: 116,
                  top: 13,
                  child: Container(
                    width: 118,
                    height: 118,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, offset: Offset(0, 6)),
                      ],
                    ),
                    child: Center(
                      child:
                          centerArtwork ??
                          (palette == null
                              ? GymIconWidget(center, size: 82)
                              : Transform.rotate(
                                  angle: -.16,
                                  child: GymIconWidget(center, size: 85),
                                )),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: palette == null ? 152 : 195,
                  end: 0,
                  top: 67,
                  bottom: 0,
                  child: const ColoredBox(color: Color(0x12000000)),
                ),
                PositionedDirectional(
                  start: 14,
                  top: 16,
                  child: BadgeLabelWidget(
                    label: firstTitle,
                    icon: first,
                    angle: -.14,
                  ),
                ),
                PositionedDirectional(
                  end: 12,
                  bottom: 12,
                  child: BadgeLabelWidget(
                    label: lastTitle,
                    icon: last,
                    angle: .11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

final class BadgeLabelWidget extends StatelessWidget {
  const BadgeLabelWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.angle,
  });
  final String label;
  final IconData icon;
  final double angle;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon == Icons.check_circle)
              const Icon(Icons.check_circle, size: 24, color: Color(0xff00875a))
            else
              GymIconWidget(icon, size: 26),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontFamily: 'UberMoveText-Medium',
                fontFamilyFallback: ['Inter'],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
