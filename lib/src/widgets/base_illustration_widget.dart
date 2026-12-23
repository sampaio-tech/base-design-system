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
  static const goalFlame = BaseOriginalIllustrationData(
    Assets.illustrationsGoalFlame,
  );
  static const goalTarget = BaseOriginalIllustrationData(
    Assets.illustrationsGoalTarget,
  );
  static const goalEnergy = BaseOriginalIllustrationData(
    Assets.illustrationsGoalEnergy,
  );
  static const macroChart = BaseOriginalIllustrationData(
    Assets.illustrationsMacroChart,
  );
  static const pestoPasta = BaseOriginalIllustrationData(
    Assets.illustrationsPestoPasta,
  );
  static const berryPancakes = BaseOriginalIllustrationData(
    Assets.illustrationsBerryPancakes,
  );
  static const grilledChicken = BaseOriginalIllustrationData(
    Assets.illustrationsGrilledChicken,
  );
  static const salmonBowl = BaseOriginalIllustrationData(
    Assets.illustrationsSalmonBowl,
  );
  static const List<BaseIllustrationData> values = [
    pestoPasta,
    berryPancakes,
    grilledChicken,
    salmonBowl,
    goalFlame,
    goalTarget,
    goalEnergy,
    macroChart,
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
    this.fit = BoxFit.contain,
    this.semanticLabel,
  });
  final BaseIllustrationData illustration;
  final double size;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    illustration.path,
    package: 'base_design_system',
    width: size,
    height: size,
    fit: fit,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
  );
}
