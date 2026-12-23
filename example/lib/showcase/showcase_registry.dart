import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

import 'demo_flow.dart';

abstract final class ShowcaseRegistry {
  static const health = DemoFlowDefinition(
    id: 'health-onboarding',
    title: 'Nutrition onboarding',
    header: 'Nutrition',
    steps: [
      DemoWelcomeStep(
        title: 'Know what you eat',
        description:
            'Track meals and discover how your daily nutrition adds up.',
        illustration: BaseIllustrationData.foodProfile,
      ),
      DemoTextStep(
        title: 'What should we call you?',
        description: 'Choose the name that appears in your personal diary.',
        field: DemoNameField(),
        label: 'Your name',
        hint: 'Enter your name',
      ),
      DemoTextStep(
        title: 'Choose a username',
        description: 'Use letters, numbers or periods.',
        field: DemoUsernameField(),
        label: 'Username',
        hint: 'your.name',
      ),
      DemoBirthdayStep(
        title: 'When were you born?',
        description: 'Choose your date of birth.',
      ),
      DemoChoiceStep(
        title: 'How do you identify?',
        description: 'You can update this later.',
        field: DemoIdentityField(),
        options: [
          DemoOption('woman', 'Woman', icon: BaseIconData.person),
          DemoOption('man', 'Man', icon: BaseIconData.person),
          DemoOption('nonbinary', 'Nonbinary', icon: BaseIconData.person),
          DemoOption(
            'prefer-not',
            'Prefer not to say',
            icon: BaseIconData.lock,
          ),
        ],
      ),
      DemoChoiceStep(
        title: 'What is your goal right now?',
        description: 'Choose what feels right for you now.',
        field: DemoHealthGoalField(),
        options: [
          DemoOption(
            'lose',
            'Lose weight',
            illustration: BaseIllustrationData.goalFlame,
          ),
          DemoOption(
            'maintain',
            'Maintain weight',
            illustration: BaseIllustrationData.goalTarget,
          ),
          DemoOption(
            'gain',
            'Gain weight',
            illustration: BaseIllustrationData.goalEnergy,
          ),
        ],
      ),
      DemoChoiceStep(
        title: 'How active are you?',
        description: 'Think about a typical week.',
        field: DemoActivityField(),
        options: [
          DemoOption(
            'light',
            'Lightly active',
            subtitle: 'Mostly seated, with some walking',
            icon: BaseIconData.clock,
          ),
          DemoOption(
            'moderate',
            'Moderately active',
            subtitle: 'Regular daily movement',
            icon: BaseIconData.heart,
          ),
          DemoOption(
            'high',
            'Very active',
            subtitle: 'Frequent exercise or physical work',
            icon: BaseIconData.fitness,
          ),
        ],
      ),
      DemoMeasurementsStep(
        title: 'What are your measurements?',
        description: 'Set your height and current weight.',
      ),
      DemoChoiceStep(
        title: 'What would you like to track?',
        description: 'Select the metrics you want to see each day.',
        field: DemoMetricField(),
        multiple: true,
        options: [
          DemoOption('energy', 'Calories', icon: BaseIconData.flame),
          DemoOption(
            'carbohydrates',
            'Carbohydrates',
            icon: BaseIconData.nutrition,
          ),
          DemoOption('protein', 'Protein', icon: BaseIconData.fitness),
          DemoOption('fat', 'Fat', icon: BaseIconData.heart),
          DemoOption('water', 'Water', icon: BaseIconData.chart),
        ],
      ),
      DemoProfileReviewStep(
        title: 'Review your profile',
        description: 'Edit any detail before continuing.',
        primaryLabel: 'Create profile',
      ),
      DemoChoiceStep(
        title: 'Log your first meal',
        description:
            'Try a local demo of the food entry options. No camera or upload is required.',
        field: DemoFoodMethodField(),
        primaryLabel: 'Add food',
        options: [
          DemoOption('photo', 'Photo', icon: BaseIconData.camera),
          DemoOption('barcode', 'Barcode', icon: BaseIconData.barcode),
          DemoOption('voice', 'Voice note', icon: BaseIconData.microphone),
          DemoOption('manual', 'Manual entry', icon: BaseIconData.edit),
        ],
      ),
      DemoFoodReviewStep(
        title: 'Your first food entry',
        description: 'Review the portion and calculated nutrition values.',
        primaryLabel: 'Save entry',
      ),
    ],
  );

  static const _recipeSteps = [
    DemoWelcomeStep(
      title: 'From your feed to your table',
      description: 'Collect recipes and cook at your own pace.',
      illustration: BaseIllustrationData.recipeBook,
    ),
    DemoChoiceStep(
      title: 'What matters in your kitchen?',
      description: 'Choose as many as you like.',
      field: DemoRecipeGoalField(),
      multiple: true,
      options: [
        DemoOption('save', 'Save recipes', icon: BaseIconData.bookmark),
        DemoOption('plan', 'Plan meals', icon: BaseIconData.calendar),
        DemoOption('shop', 'Organize shopping', icon: BaseIconData.shoppingBag),
        DemoOption('cook', 'Cook more often', icon: BaseIconData.nutrition),
      ],
    ),
    DemoChoiceStep(
      title: 'How often do you cook?',
      description: 'Think about a typical week.',
      field: DemoCookingFrequencyField(),
      options: [
        DemoOption('one', 'One or two days'),
        DemoOption('three', 'Three or four days'),
        DemoOption('five', 'Five or six days'),
        DemoOption('daily', 'Every day'),
      ],
    ),
    DemoTextStep(
      title: 'Save a recipe link',
      description:
          'Paste a recipe link to try a local import preview. Nothing is sent online.',
      field: DemoLinkField(),
      label: 'Recipe link',
      hint: 'https://example.com/recipe',
      keyboardType: TextInputType.url,
      primaryLabel: 'Preview import',
    ),
    DemoChoiceStep(
      title: 'Choose your first recipe',
      description: 'Select a recipe for your new collection.',
      field: DemoRecipeField(),
      primaryLabel: 'Save recipe',
      options: [
        DemoOption(
          'pasta',
          'Garden pasta',
          subtitle: '20 min · 2 servings',
          illustration: BaseIllustrationData.pestoPasta,
        ),
        DemoOption(
          'toast',
          'Berry pancakes',
          subtitle: '20 min · 2 servings',
          illustration: BaseIllustrationData.berryPancakes,
        ),
        DemoOption(
          'coffee',
          'Grilled chicken',
          subtitle: '30 min · 2 servings',
          illustration: BaseIllustrationData.grilledChicken,
        ),
        DemoOption(
          'bowl',
          'Salmon bowl',
          subtitle: '25 min · 2 servings',
          illustration: BaseIllustrationData.salmonBowl,
        ),
      ],
    ),
    DemoChoiceStep(
      title: 'Where do you find recipes?',
      description: 'Choose all the places you use.',
      field: DemoRecipeSourceField(),
      multiple: true,
      options: [
        DemoOption('web', 'Websites', icon: BaseIconData.globe),
        DemoOption('books', 'Books and notes', icon: BaseIconData.book),
        DemoOption('photo', 'Photos', icon: BaseIconData.camera),
        DemoOption('social', 'Shared links', icon: BaseIconData.link),
      ],
    ),
    DemoTextStep(
      title: 'Name your first collection',
      description: 'You can rename it whenever you like.',
      field: DemoBookField(),
      label: 'Collection name',
      hint: 'Weeknight meals',
      primaryLabel: 'Create collection',
    ),
    DemoRecipeReadyStep(
      title: 'Your collection is ready',
      description: 'Try opening your first recipe and adding more later.',
    ),
  ];

  static const recipe = DemoFlowDefinition(
    id: 'recipe-library',
    title: 'Recipe collection onboarding',
    header: 'Recipes',
    steps: [
      ..._recipeSteps,
      DemoChoiceStep(
        title: 'Take your recipes with you',
        description: 'Choose a sign-in method for this local example.',
        field: DemoSignInField(),
        primaryLabel: 'Finish',
        options: [
          DemoOption(
            'device',
            'Continue with device',
            icon: BaseIconData.phone,
          ),
          DemoOption(
            'account',
            'Continue with account',
            icon: BaseIconData.person,
          ),
          DemoOption('email', 'Continue with email', icon: BaseIconData.mail),
          DemoOption('later', 'Maybe later', icon: BaseIconData.next),
        ],
      ),
    ],
  );

  static const recipeRefined = DemoFlowDefinition(
    id: 'recipe-library-refined',
    title: 'Recipe onboarding, alternate sign-in',
    header: 'Recipes',
    steps: [
      ..._recipeSteps,
      DemoChoiceStep(
        title: 'Keep your collections together',
        description:
            'Choose how you would sign in. This is a local visual demo.',
        field: DemoSignInField(),
        primaryLabel: 'Finish',
        options: [
          DemoOption(
            'device',
            'Continue with device',
            subtitle: 'Use the current device',
            icon: BaseIconData.phone,
          ),
          DemoOption(
            'email',
            'Continue with email',
            subtitle: 'Use an email address',
            icon: BaseIconData.mail,
          ),
          DemoOption(
            'account',
            'Continue with account',
            subtitle: 'Use an existing account',
            icon: BaseIconData.person,
          ),
          DemoOption('later', 'Skip for now', icon: BaseIconData.next),
        ],
      ),
    ],
  );

  static const flows = [health, recipe, recipeRefined];

  static final List<DemoRoute> routes = List.unmodifiable([
    for (final flow in flows)
      for (var index = 0; index < flow.steps.length; index++)
        DemoRoute(flow: flow, index: index),
  ]);
}
