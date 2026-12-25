import 'fonts.dart';
import 'nutrition_icon_widget.dart';
import 'guided_setup_widget.dart';
import 'lunch_plan.dart';
import 'concept_widget.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'copy.dart';
import 'profile_widget.dart';
import 'meal_widget.dart';
import 'macro_onboarding_widget.dart';
import 'breakfast_scene_widget.dart';

part 'macro_premium_widget.dart';

@immutable
sealed class JourneyStep {
  const JourneyStep();
}

final class Welcome extends JourneyStep {
  const Welcome();
}

final class Name extends JourneyStep {
  const Name();
}

final class Username extends JourneyStep {
  const Username();
}

final class Profile extends JourneyStep {
  const Profile([this.page = 4]);
  final int page;
}

final class Benefits extends JourneyStep {
  const Benefits();
}

final class Comparison extends JourneyStep {
  const Comparison();
}

final class Trial extends JourneyStep {
  const Trial();
}

@immutable
sealed class Subscription {
  const Subscription();
}

final class Annual extends Subscription {
  const Annual();
}

final class Monthly extends Subscription {
  const Monthly();
}

final class JourneyWidget extends StatefulWidget {
  const JourneyWidget({
    super.key,
    required this.start,
    required this.onExit,
    this.returnToIndex = false,
  });
  final bool returnToIndex;
  final JourneyStep start;
  final VoidCallback onExit;
  @override
  State<JourneyWidget> createState() => _JourneyWidgetState();
}

final class _JourneyWidgetState extends State<JourneyWidget> {
  late List<JourneyStep> history = [widget.start];
  Subscription plan = const Annual();
  LunchPlan trialLunches = const PendingLunchPlan();
  final name = TextEditingController(text: 'Lucas');
  final username = TextEditingController(text: '@lucas.silva');
  int? mealCount;
  final comparisonFocus = FocusNode();
  final trialFocus = FocusNode();
  bool noticeOpen = false;
  @override
  void dispose() {
    name.dispose();
    username.dispose();
    comparisonFocus.dispose();
    trialFocus.dispose();
    super.dispose();
  }

  void go(JourneyStep next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (next is Welcome) trialLunches = const PendingLunchPlan();
      history = next is Welcome ? [next] : [...history, next];
    });
  }

  Future<void> notice(String title, {String? explanation}) {
    final copy = JourneyCopy.of(context);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return BaseAdaptiveSheetWidget.show<void>(
        context,
        topGap: MediaQuery.textScalerOf(context).scale(16) > 20 ? 0.32 : 0.58,
        child: JourneyNoticeWidget(
          title: title,
          message: explanation ?? copy.demo,
        ),
      );
    }
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(explanation ?? copy.demo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> showOfferNotice(
    BuildContext origin,
    JourneyStep step,
    String title,
    String message,
    FocusNode? focus,
  ) async {
    if (noticeOpen || history.last != step) return;
    noticeOpen = true;
    final gesture = Navigator.of(
      origin,
      rootNavigator: true,
    ).userGestureInProgressNotifier;
    try {
      await notice(title, explanation: message);
    } finally {
      noticeOpen = false;
      void restore() {
        if (gesture.value) return;
        gesture.removeListener(restore);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !origin.mounted || history.last != step) return;
          if (ModalRoute.of(origin)?.isCurrent != true) return;
          if (focus?.context != null) focus?.requestFocus();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }

      if (gesture.value) {
        gesture.addListener(restore);
      } else {
        restore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    void back() {
      if (history.length > 1) {
        setState(() => history = history.sublist(0, history.length - 1));
        return;
      }
      void replace(JourneyStep value) => setState(() => history = [value]);
      switch (history.last) {
        case Welcome():
          widget.onExit();
        case Name():
          replace(const Welcome());
        case Username():
          replace(const Name());
        case Profile():
          replace(const Username());
        case Benefits():
          replace(const Profile(12));
        case Comparison():
          replace(const Benefits());
        case Trial():
          replace(const Comparison());
      }
    }

    return BaseFlowWidget<JourneyStep>(
      steps: history,
      delegateFirstBack:
          widget.returnToIndex &&
          (history.first is Welcome || history.first is Benefits),
      onBack: back,
      builder: (context, step) {
        final copy = JourneyCopy.of(context);
        final colors = BaseThemeWidget.of(context).colors;
        final premium = step is Benefits || step is Comparison || step is Trial;
        final identity = step is Username;
        final controller = identity ? username : name;
        final valid = identity
            ? RegExp(
                r'^@?[a-zA-Z0-9]+(?:\.[a-zA-Z0-9]+)*$',
              ).hasMatch(controller.text)
            : controller.text.trim().isNotEmpty;
        final annual = plan is Annual;
        final concept = Concept.of(context);
        final menuOffer =
            concept is Menu && (step is Comparison || step is Trial);
        final sampleTrial = step is Trial && (concept is Camera || menuOffer);
        final premiumAction = sampleTrial
            ? copy.aboutDemo
            : menuOffer
            ? (annual ? copy.menuAnnualPreview : copy.menuMonthlyPreview)
            : annual
            ? copy.tryFree
            : copy.subscribe;
        void closeOffer() {
          if (concept is! Menu) {
            go(const Welcome());
            return;
          }
          if (history.last != step) return;
          if (history.first is Welcome ||
              history.first is Profile ||
              history.first is Name ||
              history.first is Username) {
            setState(() => history = [history.first]);
          } else {
            widget.onExit();
          }
        }

        void advance() {
          if (concept is Menu && history.last != step) return;
          if (menuOffer && (step is Trial || !annual)) {
            showOfferNotice(
              context,
              step,
              copy.aboutDemo,
              annual ? copy.menuAnnualNotice : copy.menuMonthlyNotice,
              annual ? trialFocus : comparisonFocus,
            );
            return;
          }
          switch (step) {
            case Welcome():
              go(const Name());
            case Name():
              go(const Username());
            case Username():
              go(const Profile());
            case Profile():
              return;
            case Benefits():
              go(const Comparison());
            case Comparison():
              annual ? go(const Trial()) : notice(copy.monthlyPrice);
            case Trial():
              if (sampleTrial) {
                showOfferNotice(
                  context,
                  step,
                  copy.aboutDemo,
                  copy.cameraTrialNotice,
                  trialFocus,
                );
              } else {
                notice(copy.tryFree);
              }
          }
        }

        if (premium && concept is MacroSecret) {
          return MacroPremiumWidget(
            step: step,
            plan: plan,
            photograph: concept.photograph,
            onSelect: (value) => setState(() => plan = value),
            onClose: () {
              final profileIndex = history.lastIndexWhere(
                (item) => item is Profile,
              );
              if (profileIndex < 0) {
                go(const Welcome());
              } else {
                setState(() => history = history.sublist(0, profileIndex + 1));
              }
            },
            onAdvance: () {
              if (history.last != step) return;
              if (step is Trial) {
                notice(copy.simulateTrial);
              } else if (step is Comparison && !annual) {
                notice(copy.monthlyAmount);
              } else {
                advance();
              }
            },
            onRestore: () =>
                notice(copy.restore, explanation: copy.restoreDemo),
            onTerms: () => notice(copy.terms, explanation: copy.termsDemo),
            onPrivacy: () =>
                notice(copy.privacy, explanation: copy.privacyDemo),
          );
        }
        if (step is Welcome && concept is MacroSecret) {
          return MacroWelcomeWidget(
            photograph: concept.photograph,
            onStart: advance,
            onAccount: () => notice(copy.account),
          );
        }
        if (!premium && concept is! MacroSecret) {
          return GuidedSetupWidget(
            initial: switch (step) {
              Profile(:final page) => page,
              Name() => 2,
              Username() => 3,
              _ => 1,
            },
            onExit: widget.onExit,
            onMenuPremium: (count) {
              if (history.last != step) return;
              mealCount = count;
              go(const Benefits());
            },
            onComplete: (decision) {
              if (concept is Fitness) trialLunches = decision;
              go(const Benefits());
            },
          );
        }
        if (step case Profile(:final page)) {
          return ProfileWidget(
            initial: page,
            name: name.text,
            username: username.text,
            onPrevious: back,
            onPremium: () {
              if (history.last is Profile) go(const Benefits());
            },
            onExit: widget.onExit,
          );
        }
        final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

        final footer = premium
            ? 14.0
            : keyboard
            ? 57.0
            : 38.0;
        return BaseScaffoldWidget(
          minimum: EdgeInsets.fromLTRB(
            20,
            44,
            20,
            keyboard &&
                    MediaQuery.sizeOf(context).height -
                            MediaQuery.viewInsetsOf(context).bottom <
                        500
                ? 8
                : footer,
          ),
          header: premium
              ? Transform.translate(
                  offset: const Offset(0, 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: JourneyTextWidget(
                          '${Concept.of(context).title} Premium',
                          usesDisplayFallback ? 19 : 20,
                          30,
                          bold: true,
                          tracking: usesDisplayFallback ? -.30 : null,
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints.tightFor(
                          width: 48,
                          height: 48,
                        ),
                        alignment: AlignmentDirectional.centerEnd,
                        padding: EdgeInsets.zero,
                        onPressed: closeOffer,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        icon: CircleAvatar(
                          radius: 18,
                          backgroundColor: colors.backgroundSecondary,
                          child: Icon(
                            Icons.close,
                            size: 17,
                            color: colors.contentPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SetupProgressWidget(page: identity ? 3 : 2, onPrevious: back),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (premium) ...[
                SizedBox(height: step is Benefits ? 13 : 19),
                if (step is Benefits) ...[
                  const MealWidget(compact: true),
                  const SizedBox(height: 17),
                ],
                JourneyTextWidget(
                  step is Benefits
                      ? Concept.of(context).headline(copy)
                      : step is Comparison
                      ? copy.comparison
                      : copy.trial,
                  33,
                  36,
                  bold: true,
                  tracking: step is Comparison ? -1.36 : -1.65,
                ),
                SizedBox(
                  height: step is Benefits
                      ? 13
                      : step is Trial
                      ? 12
                      : 17,
                ),
                if (step is Trial)
                  TimelineWidget(lunchPlan: trialLunches, mealCount: mealCount)
                else ...[
                  FeaturesWidget(compare: step is Comparison),
                  const SizedBox(height: 18),
                  PlansWidget(
                    plan: plan,
                    onSelect: (value) => setState(() => plan = value),
                  ),
                ],
              ] else ...[
                const SizedBox(height: 8),
                JourneyTextWidget(copy.profile, 14, 20, muted: true),
                const SizedBox(height: 19),
                if (identity)
                  JourneyTextWidget(
                    copy.user,
                    30.5,
                    36,
                    bold: true,
                    tracking: -.78,
                  )
                else
                  CompactQuestionWidget(copy.name),
                const SizedBox(height: 12),
                JourneyTextWidget(
                  identity ? copy.rules : copy.hint,
                  16,
                  23,
                  muted: true,
                  tracking: -.34,
                ),
                const SizedBox(height: 40),
                Semantics(
                  label: identity ? copy.userLabel : copy.nameLabel,
                  child: BaseDisplayInputWidget(
                    key: ValueKey(identity),
                    controller: controller,
                    autofocus: !identity,
                    style: displayStyle(context, colors, identity ? 34 : 35)
                        .copyWith(
                          height: 57 / (identity ? 34 : 35),
                          letterSpacing: identity ? -.95 : -.45,
                        ),
                    hint: identity ? copy.user : copy.name,
                    onSubmitted: (_) {
                      if (valid) advance();
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (identity || !valid) ...[
                  const SizedBox(height: 24),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Icon(
                              valid ? Icons.check_circle : Icons.error,
                              color: valid ? colors.positive : colors.negative,
                              size: 26,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: JourneyTextWidget(
                                valid
                                    ? copy.available
                                    : identity
                                    ? copy.invalidUsername
                                    : copy.requiredName,
                                14,
                                19,
                                muted: true,
                                tracking: -.23,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              if (premium) ...[
                JourneyTextWidget(
                  menuOffer && !annual
                      ? copy.menuMonthlyDisclaimer
                      : sampleTrial || menuOffer
                      ? copy.sampleTrialDisclaimer
                      : annual
                      ? copy.disclaimer
                      : copy.noTrial,
                  14,
                  19,
                  muted: true,
                  center: true,
                  tracking: annual ? -.31 : null,
                ),
                const SizedBox(height: 13.5),
              ],
              BasePressButtonWidget(
                focusNode: sampleTrial
                    ? trialFocus
                    : menuOffer
                    ? comparisonFocus
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.contentPrimary,
                  foregroundColor: colors.contentInverse,
                  minimumSize: Size(0, premium ? 54 : 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: sampleTrial || menuOffer
                      ? const TextStyle(
                          fontFamily: 'RecipeAction',
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          letterSpacing: -.1,
                        )
                      : primaryActionStyle(
                          context,
                          TextStyle(
                            fontFamily: BaseThemeWidget.of(
                              context,
                            ).typography.familyFor(BaseTextRole.labelLarge),
                            fontFamilyFallback: const ['Inter'],
                            letterSpacing: premium ? -.1 : 0,
                            fontSize: premium ? 17 : 18,
                            fontWeight: FontWeight.w500,
                          ),
                          fallbackSpacing: premium ? .28 : .4,
                        ),
                ),
                onPressed: premium || valid ? advance : null,
                child: Text(premium ? premiumAction : copy.next),
              ),
              if (premium)
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    for (final label in [
                      copy.restore,
                      copy.terms,
                      copy.privacy,
                    ])
                      TextButton(
                        onPressed: () {
                          if (!menuOffer) {
                            notice(label);
                            return;
                          }
                          showOfferNotice(
                            context,
                            step,
                            label,
                            label == copy.restore
                                ? copy.restoreDemo
                                : label == copy.terms
                                ? copy.termsDemo
                                : copy.privacyDemo,
                            FocusManager.instance.primaryFocus,
                          );
                        },
                        style: TextButton.styleFrom(
                          alignment: const Alignment(0, -.18),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontFamily: BaseThemeWidget.of(
                              context,
                            ).typography.familyFor(BaseTextRole.labelLarge),
                            fontFamilyFallback: const ['Inter'],
                            letterSpacing: 0,
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                            color: colors.contentPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

TextStyle displayStyle(BuildContext context, BaseColors colors, double size) =>
    TextStyle(
      color: colors.contentPrimary,
      fontFamily: BaseThemeWidget.of(
        context,
      ).typography.familyFor(BaseTextRole.display),
      fontFamilyFallback: const ['Inter'],
      fontWeight: FontWeight.bold,
      fontSize: size,
      letterSpacing: size >= 30
          ? -0.65
          : size == 22
          ? -.22
          : 0,
    );

final class JourneyTextWidget extends StatelessWidget {
  const JourneyTextWidget(
    this.text,
    this.size,
    this.height, {
    super.key,
    this.bold = false,
    this.muted = false,
    this.center = false,
    this.strong = false,
    this.tracking,
  });
  final String text;
  final double size, height;
  final bool bold, muted, center, strong;
  final double? tracking;
  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style:
          (bold
                  ? displayStyle(context, colors, size)
                  : TextStyle(
                      fontFamily: BaseThemeWidget.of(context).typography
                          .familyFor(
                            strong
                                ? BaseTextRole.emphasis
                                : muted
                                ? BaseTextRole.paragraphMedium
                                : BaseTextRole.labelMedium,
                          ),
                      fontFamilyFallback: const ['Inter'],
                      fontSize: size,
                      letterSpacing: muted && size == 16
                          ? -.22
                          : muted && size == 14
                          ? -.08
                          : 0,
                      fontWeight: strong
                          ? FontWeight.bold
                          : muted
                          ? FontWeight.normal
                          : FontWeight.w500,
                      color: muted
                          ? colors.contentSecondary
                          : colors.contentPrimary,
                    ))
              .copyWith(height: height / size, letterSpacing: tracking),
    );
  }
}

final class PlansWidget extends StatelessWidget {
  const PlansWidget({super.key, required this.plan, required this.onSelect});
  final Subscription plan;
  final ValueChanged<Subscription> onSelect;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return BasePlanSelectorWidget<Subscription>(
      selected: plan,
      onChanged: onSelect,
      first: BasePlanChoice(
        value: const Annual(),
        title: JourneyTextWidget(copy.annual, 16, 24),
        amount: JourneyTextWidget(
          copy.price,
          22,
          27,
          bold: true,
          tracking: -.86,
        ),
        detail: JourneyTextWidget(
          copy.perMonth,
          14,
          19,
          muted: true,
          tracking: -.49,
        ),
      ),
      second: BasePlanChoice(
        value: const Monthly(),
        title: JourneyTextWidget(copy.monthly, 16, 24),
        amount: JourneyTextWidget(
          copy.monthlyPrice,
          22,
          27,
          bold: true,
          tracking: -1.07,
        ),
        detail: JourneyTextWidget(
          copy.noTrial,
          14,
          19,
          muted: true,
          tracking: -.3,
        ),
      ),
    );
  }
}

final class FeatureIconWidget extends StatelessWidget {
  const FeatureIconWidget(this.index, {super.key, this.size = 24});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FeaturePainter(index));
}

final class _FeaturePainter extends CustomPainter {
  const _FeaturePainter(this.index);
  final int index;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint();
    const blue = Color(0xff276ef1),
        sky = Color(0xff7bcdff),
        mint = Color(0xff60d69d),
        ink = Color(0xff1c314c),
        violet = Color(0xff774be8);
    void box(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double radius = 0,
    ]) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
      paint..color = color,
    );
    void dot(double x, double y, double r, Color color) =>
        canvas.drawCircle(Offset(x, y), r, paint..color = color);
    switch (index) {
      case 0:
        box(3, 1, 17, 22, sky);
        canvas.drawPath(
          Path()
            ..moveTo(14, 1)
            ..lineTo(20, 7)
            ..lineTo(14, 7),
          paint..color = blue,
        );
        for (int i = 0; i < 3; i++) {
          box(6, 9.0 + i * 4, i == 2 ? 6 : 10, 1.6, ink);
        }
      case 1:
        canvas.save();
        canvas.clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(const Rect.fromLTWH(0, 0, 24, 24))
            ..addOval(
              Rect.fromCenter(
                center: const Offset(12, 12),
                width: 8.8,
                height: 8.8,
              ),
            ),
        );

        canvas.drawArc(
          const Rect.fromLTWH(1, 1, 22, 22),
          .12,
          4.46,
          true,
          paint..color = blue,
        );
        canvas.drawArc(
          const Rect.fromLTWH(2, 0, 22, 22),
          -1.57,
          1.57,
          true,
          paint..color = mint,
        );
        canvas.restore();
      case 2:
        box(1, 6, 22, 14, blue, 1);
        canvas.drawPath(
          Path()
            ..moveTo(5, 7)
            ..lineTo(8, 3)
            ..lineTo(16, 3)
            ..lineTo(19, 7),
          paint..color = blue,
        );
        dot(12, 13, 5.5, sky);
        dot(12, 13, 3.5, ink);
        dot(13, 12, 1.2, Colors.white);
      case 3:
        canvas.drawOval(
          const Rect.fromLTWH(7.7, 1.5, 8.6, 14.2),
          paint..color = violet,
        );
        const lavender = Color(0xffb99bff);
        canvas.drawArc(
          const Rect.fromLTWH(4, 2, 16, 16),
          0,
          3.15,
          false,
          Paint()
            ..color = lavender
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        box(11, 17, 2, 5, lavender);
        box(8, 20.5, 8, 2, lavender, 1);
      default:
        box(2, 11, 4, 10, sky, 2);
        box(10, 2, 4, 19, blue, 2);
        box(18, 7, 4, 14, mint, 2);
    }
  }

  @override
  bool shouldRepaint(_FeaturePainter oldDelegate) => index != oldDelegate.index;
}

final class FeaturesWidget extends StatelessWidget {
  const FeaturesWidget({super.key, required this.compare});
  final bool compare;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final names = Concept.of(context).features(copy);
    if (!compare) {
      return Column(
        children: [
          for (final (index, name) in names.indexed.skip(2))
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 39),
              child: Semantics(
                label: name,
                excludeSemantics: true,
                child: Row(
                  children: [
                    BenefitIconWidget(index, size: 28),
                    const SizedBox(width: 13),
                    Expanded(
                      child: JourneyTextWidget(
                        name,
                        16,
                        20,
                        tracking: usesLabelFallback ? -.18 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    return BaseComparisonWidget(
      heading: BaseComparisonHeading(
        label: JourneyTextWidget(copy.features, 15, 20, strong: true),
        first: JourneyTextWidget(copy.free, 15, 20, strong: true),
        second: const JourneyTextWidget('Premium', 15, 20, strong: true),
      ),
      features: [
        for (final (index, name) in names.indexed)
          BaseComparisonFeature(
            semanticLabel: copy.featureAvailability(name, index < 2),
            leading: BenefitIconWidget(index, size: 21),
            label: JourneyTextWidget(name, 15, 20),
            first: Icon(
              index < 2 ? Icons.check : Icons.remove,
              size: 16,
              color: colors.contentPrimary,
            ),
            second: Icon(Icons.check_circle, size: 20, color: colors.positive),
          ),
      ],
    );
  }
}

final class TimelineWidget extends StatelessWidget {
  const TimelineWidget({
    super.key,
    this.lunchPlan = const PendingLunchPlan(),
    this.mealCount,
  });

  final int? mealCount;

  final LunchPlan lunchPlan;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final concept = Concept.of(context);
    if (concept is MacroSecret) return const MacroTrialWidget();
    final timeline = concept.timeline(
      copy,
      lunchPlan: lunchPlan,
      mealCount: mealCount,
    );
    final sample = concept is Camera || concept is Menu;
    final end = sample ? copy.sampleTrialEnd : copy.sevenDetail;
    return BaseTimelineWidget(
      introduction: JourneyTextWidget(
        sample ? copy.sampleTrialIntro : copy.intro,
        16,
        23,
        muted: true,
      ),
      steps: [
        for (final item in [
          (2, copy.today, timeline.$1),
          (4, copy.six, timeline.$2),
          (0, copy.seven, end),
        ])
          BaseTimelineStep(
            marker: BenefitIconWidget(item.$1, size: 26),
            markerColor: switch (concept) {
              MacroSecret() => const Color(0xffd6e6ff),
              Fitness() => const Color(0xffc0efda),
              Camera() => const Color(0xffe6daff),
              Menu() => const Color(0xffffe3c3),
            },
            title: JourneyTextWidget(
              item.$2,
              18,
              23,
              bold: true,
              tracking: -.52,
            ),
            description: JourneyTextWidget(
              item.$3,
              15,
              21,
              muted: true,
              tracking: -.32,
            ),
          ),
      ],
      summary: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        decoration: BoxDecoration(
          color: colors.backgroundSecondary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TrialChargeWidget(
              label: copy.total,
              amount: copy.zero,
              emphasized: true,
            ),
            const SizedBox(height: 24),
            TrialChargeWidget(
              label: sample ? copy.sampleAnnualPrice : copy.after,
              amount: copy.year,
            ),
          ],
        ),
      ),
    );
  }
}

final class TrialChargeWidget extends StatelessWidget {
  const TrialChargeWidget({
    super.key,
    required this.label,
    required this.amount,
    this.emphasized = false,
    this.labelStyle,
    this.amountStyle,
  });
  final String label;
  final String amount;
  final bool emphasized;
  final TextStyle? labelStyle, amountStyle;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [
        if (labelStyle != null)
          Text(label, style: labelStyle)
        else
          JourneyTextWidget(label, 16, 24, tracking: -.16),
        if (amountStyle != null)
          Text(amount, style: amountStyle)
        else
          JourneyTextWidget(
            amount,
            emphasized ? 19 : 16,
            24,
            bold: emphasized,
            tracking: emphasized ? -.85 : -.24,
          ),
      ],
    ),
  );
}

final class BenefitIconWidget extends StatelessWidget {
  const BenefitIconWidget(this.index, {super.key, this.size = 24});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) {
    final concept = Concept.of(context);
    final icon = switch (concept) {
      MacroSecret() => null,
      Fitness() => [
        null,
        Icons.water_drop,
        Icons.rice_bowl,
        Icons.track_changes,
        null,
      ][index],
      Camera() => [
        null,
        Icons.local_fire_department,
        null,
        Icons.rice_bowl,
        Icons.donut_small,
      ][index],
      Menu() => [
        null,
        Icons.water_drop,
        Icons.rice_bowl,
        Icons.apple,
        Icons.check_circle,
      ][index],
    };
    if (icon == null) {
      return FeatureIconWidget(index, size: size);
    }
    return NutritionIconWidget(icon, size: size);
  }
}

final class SetupProgressWidget extends StatelessWidget {
  const SetupProgressWidget({
    super.key,
    required this.page,
    required this.onPrevious,
  });
  final int page;
  final VoidCallback onPrevious;
  @override
  Widget build(BuildContext context) => BaseStepHeaderWidget(
    page: page,
    count: 12,
    labelSpacing: usesLabelFallback && page < 10 ? -.55 : null,
    label: '$page ${JourneyCopy.of(context).ofWord} 12',
    onPrevious: onPrevious,
  );
}

final class JourneyNoticeWidget extends StatelessWidget {
  const JourneyNoticeWidget({
    super.key,
    required this.title,
    required this.message,
  });
  final String title, message;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        header: true,
        child: JourneyTextWidget(title, 26, 32, bold: true),
      ),
      const SizedBox(height: 16),
      JourneyTextWidget(message, 17, 23),
      const SizedBox(height: 24),
      BasePressButtonWidget(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('OK'),
      ),
    ],
  );
}
