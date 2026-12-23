import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../generated/assets.gen.dart';

@immutable
sealed class BaseIllustrationData {
  const BaseIllustrationData(this.path);
  final String path;
  static const coffee = BaseOriginalIllustrationData(
    Assets.illustrationsCoffee,
  );
  static const dinner = BaseOriginalIllustrationData(
    Assets.illustrationsDinner,
  );
  static const foodProfile = BaseOriginalIllustrationData(
    Assets.illustrationsFoodProfile,
  );
  static const meal = BaseOriginalIllustrationData(Assets.illustrationsMeal);
  static const recipeBook = BaseOriginalIllustrationData(
    Assets.illustrationsRecipeBook,
  );
  static const pasta = BaseOriginalIllustrationData(Assets.illustrationsPasta);
  static const toast = BaseOriginalIllustrationData(Assets.illustrationsToast);
  static const snack = BaseOriginalIllustrationData(Assets.illustrationsSnack);
  static const List<BaseIllustrationData> values = [
    coffee,
    dinner,
    foodProfile,
    meal,
    pasta,
    recipeBook,
    snack,
    toast,
  ];
}

final class BaseOriginalIllustrationData extends BaseIllustrationData {
  const BaseOriginalIllustrationData(super.path);
}

final class BaseIllustrationWidget extends StatelessWidget {
  const BaseIllustrationWidget(
    this.illustration, {
    super.key,
    this.size = 40,
    this.semanticLabel,
  });
  final BaseIllustrationData illustration;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    illustration.path,
    package: 'base_design_system',
    width: size,
    height: size,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
  );
}
