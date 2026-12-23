import 'package:flutter/material.dart';
import '../theme/exports.dart';
import 'base_text_widget.dart';

final class BaseAvatarWidget extends StatelessWidget {
  const BaseAvatarWidget({
    super.key,
    required this.label,
    this.image,
    this.size = 48,
    this.fallback = '',
  });

  final String label;
  final ImageProvider? image;
  final double size;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(
        child: ClipOval(
          child: SizedBox.square(
            dimension: size,
            child: ColoredBox(
              color: colors.backgroundTertiary,
              child: image == null
                  ? Center(
                      child: BaseTextWidget(
                        fallback,
                        role: BaseTextRole.labelMedium,
                      ),
                    )
                  : Image(
                      image: image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: BaseTextWidget(
                          fallback,
                          role: BaseTextRole.labelMedium,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
