import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/gym_subscription_widget.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart' show TrialChargeWidget;
import 'kitchen_artwork_widget.dart';
import 'kitchen_copy.dart';
import 'kitchen_data.dart';
import 'kitchen_parts_widget.dart';
import 'serving_controls_widget.dart';

final class PlusPreviewWidget extends StatelessWidget {
  const PlusPreviewWidget({
    super.key,
    required this.stage,
    required this.photos,
    required this.offer,
    required this.select,
    required this.open,
    required this.back,
    required this.close,
  });

  final KitchenPlus stage;
  final KitchenPhotos? photos;
  final KitchenOffer offer;
  final ValueChanged<KitchenOffer> select;
  final ValueChanged<KitchenStage> open;
  final VoidCallback back, close;

  Future<void> explain(
    BuildContext context,
    String title,
    String message, {
    bool review = false,
  }) async {
    final copy = KitchenCopy.of(context);
    final accepted = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(title),
        content: Text(message),
        actions: [
          if (review)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(copy.cancel),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (context.mounted && review && accepted == true) close();
  }

  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    final prices = JourneyCopy.of(context);
    final palette = ServingPalette.of(context);
    final summary = copy.offerSummary(offer, prices.monthlyPrice);
    final introduction = stage is TrialExplainer;
    final picker = stage is TrialPicker;
    final selectPeriod = introduction && !offer.monthly;
    final compact =
        MediaQuery.sizeOf(context).height < 700 ||
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(16) > 18;
    final legal = GymLegalWidget(
      short: false,
      onExplain: (name) => explain(
        context,
        name,
        name == prices.restore
            ? prices.restoreDemo
            : name == prices.terms
            ? prices.termsDemo
            : prices.privacyDemo,
      ),
    );
    return BaseScaffoldWidget(
      minimum: const EdgeInsets.fromLTRB(20, 47, 20, 15),
      header: BaseActionBarWidget(
        children: [
          if (introduction)
            const SizedBox.square(
              dimension: 48,
              child: Center(child: PlusSpotWidget(BaseIconData.star)),
            )
          else
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: back,
              icon: const BaseIconWidget(BaseIconData.back, size: 32),
            ),
          const Expanded(
            child: ServingTextWidget(
              'ReciMe Plus',
              20,
              bold: true,
              center: true,
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: close,
            icon: KitchenArtworkWidget(
              RecipeArtwork.close,
              size: 25,
              tint: palette.primary,
            ),
          ),
        ],
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (introduction) ...[
            PlusExplanationWidget(offer),
            if (offer.monthly)
              TextButton(
                onPressed: () => open(const KitchenPlans()),
                child: ServingTextWidget(
                  copy.allPlans,
                  16,
                  bold: true,
                  accent: true,
                ),
              ),
          ] else ...[
            if (picker)
              ProductStripWidget(
                photos,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            else
              DishPhotoWidget(
                const Salmon(),
                photos,
                height: 132,
                label: 'ReciMe Plus',
                icon: Icons.star,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            const SizedBox(height: 16),
            KitchenHeadingWidget(picker ? copy.test : copy.keep, large: true),
            const SizedBox(height: 14),
            if (picker) ...[
              if (offer.monthly)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ServingTextWidget(
                    copy.activateAnnual,
                    15,
                    muted: true,
                  ),
                ),
              for (final period in const [FreeWeek(), PaidThirtyDays()])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PlusChoiceWidget(
                    label: copy.trialName(period),
                    detail: copy.renew,
                    icon: period is FreeWeek
                        ? BaseIconData.star
                        : BaseIconData.wallet,
                    selected: !offer.monthly && period == offer.trial,
                    choose: () => select(offer.choose(period)),
                  ),
                ),
            ] else ...[
              ServingTextWidget(copy.weekly, 16, muted: true),
              const SizedBox(height: 18),
              Flex(
                direction: compact ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: compact
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  for (final monthly in const [false, true])
                    Flexible(
                      flex: compact ? 0 : 1,
                      fit: compact ? FlexFit.loose : FlexFit.tight,
                      child: PlusChoiceWidget(
                        label: monthly ? prices.monthly : prices.annual,
                        price: monthly ? prices.monthlyPrice : prices.price,
                        detail: monthly ? copy.noTrial : prices.perMonth,
                        selected: monthly == offer.monthly,
                        choose: () => select(offer.switchPlan(monthly)),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            if (!offer.monthly)
              MergeSemantics(
                child: SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  secondary: const PlusSpotWidget(BaseIconData.mail),
                  title: ServingTextWidget(copy.reminder, 16, bold: true),
                  subtitle: ServingTextWidget(copy.twoDays, 14, muted: true),
                  value: offer.reminder,
                  activeTrackColor: palette.action,
                  onChanged: (enabled) => select(offer.withReminder(enabled)),
                ),
              )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const PlusSpotWidget(BaseIconData.wallet),
                title: ServingTextWidget(copy.noTrial, 17, bold: true),
                subtitle: ServingTextWidget(copy.monthlyOnly, 15, muted: true),
              ),
            if (picker || !offer.monthly)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () =>
                    open(picker ? const KitchenPlans() : const TrialPicker()),
                child: ServingTextWidget(
                  picker ? copy.allPlans : copy.changePeriod,
                  16,
                  bold: true,
                  accent: true,
                ),
              ),
          ],
          if (compact) legal,
          const SizedBox(height: 12),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(height: 1, color: palette.rule),
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: ServingTextWidget(summary, 14, bold: true, center: true),
          ),
          if (!offer.monthly)
            ServingTextWidget(
              copy.renewalNotice,
              14,
              muted: true,
              center: true,
            ),
          ServingTextWidget(copy.previewLabel, 13, muted: true, center: true),
          const SizedBox(height: 10),
          BasePressButtonWidget(
            key: const ValueKey('plus-review'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.action,
              foregroundColor: palette.onAction,
              minimumSize: const Size(48, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            ),
            onPressed: () {
              if (selectPeriod) {
                open(const TrialPicker());
                return;
              }
              explain(
                context,
                copy.reviewOffer(offer),
                [
                  summary,
                  copy.demo,
                  if (!offer.monthly) copy.reminderPreview,
                ].join('\n\n'),
                review: true,
              );
            },
            child: Text(
              selectPeriod ? copy.selectPeriod : copy.reviewOffer(offer),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'RecipeAction',
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (!compact) legal,
        ],
      ),
    );
  }
}

final class PlusSpotWidget extends StatelessWidget {
  const PlusSpotWidget(this.icon, {super.key});
  final BaseIconData icon;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    return CircleAvatar(
      radius: 20,
      backgroundColor: palette.tint,
      child: BaseIconWidget(icon, color: palette.action, size: 24),
    );
  }
}

final class PlusExplanationWidget extends StatelessWidget {
  const PlusExplanationWidget(this.offer, {super.key});
  final KitchenOffer offer;
  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    final prices = JourneyCopy.of(context);
    final palette = ServingPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        KitchenHeadingWidget(copy.unlimited, large: true),
        const SizedBox(height: 28),
        KitchenHeadingWidget(offer.monthly ? prices.monthly : copy.how),
        const SizedBox(height: 24),
        BaseTimelineWidget(
          steps: [
            BaseTimelineStep(
              markerColor: palette.tint,
              marker: PlusSpotWidget(
                offer.monthly ? BaseIconData.wallet : BaseIconData.star,
              ),
              title: ServingTextWidget(prices.today, 18, bold: true),
              description: ServingTextWidget(
                offer.monthly ? copy.noTrial : copy.trialName(offer.trial),
                16,
                muted: true,
              ),
            ),
            if (!offer.monthly) ...[
              BaseTimelineStep(
                markerColor: palette.tint,
                marker: const PlusSpotWidget(BaseIconData.mail),
                title: ServingTextWidget(
                  offer.reminder ? copy.optionalReminder : copy.reminderOff,
                  18,
                  bold: true,
                ),
                description: ServingTextWidget(
                  offer.reminder ? copy.twoDays : copy.reminderPreview,
                  16,
                  muted: true,
                ),
              ),
              BaseTimelineStep(
                markerColor: palette.tint,
                marker: const PlusSpotWidget(BaseIconData.calendar),
                title: ServingTextWidget(
                  copy.trialEnd(offer.trial),
                  18,
                  bold: true,
                ),
                description: ServingTextWidget(
                  copy.annualStart,
                  16,
                  muted: true,
                ),
              ),
            ],
          ],
          summary: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TrialChargeWidget(
                    label: prices.total,
                    amount: offer.monthly
                        ? prices.monthlyPrice
                        : offer.trial is FreeWeek
                        ? prices.zero
                        : copy.initialPaidAmount,
                    amountStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: palette.action,
                    ),
                  ),
                  if (!offer.monthly) ...[
                    const SizedBox(height: 18),
                    TrialChargeWidget(label: prices.after, amount: prices.year),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

final class PlusChoiceWidget extends StatelessWidget {
  const PlusChoiceWidget({
    super.key,
    required this.label,
    required this.detail,
    required this.selected,
    required this.choose,
    this.price,
    this.icon,
  });

  final String label, detail;
  final String? price;
  final BaseIconData? icon;
  final bool selected;
  final VoidCallback choose;

  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration;
    final badge = SizedBox.square(
      dimension: 20,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? palette.action : palette.border,
            width: 2,
          ),
        ),
        child: BaseSelectionMotionWidget(
          selected: selected,
          child: CircleAvatar(
            backgroundColor: palette.action,
            child: CircleAvatar(radius: 4, backgroundColor: palette.onAction),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: [label, ?price, detail].join(', '),
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: true,
      onTap: choose,
      child: BasePressButtonWidget(
        style: FilledButton.styleFrom(
          foregroundColor: palette.primary,
          backgroundColor: selected ? palette.tint : palette.surface,
          animationDuration: duration,
          minimumSize: const Size(48, 78),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(
            color: selected ? palette.action : Colors.transparent,
            width: 2,
          ),
        ),
        onPressed: choose,
        child: Row(
          children: [
            if (icon case final symbol?) ...[
              PlusSpotWidget(symbol),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: ServingTextWidget(label, 16, bold: true)),
                      if (price != null) badge,
                    ],
                  ),
                  if (price case final amount?) ...[
                    const SizedBox(height: 14),
                    ServingTextWidget(amount, 22, bold: true),
                  ],
                  const SizedBox(height: 4),
                  ServingTextWidget(detail, 14, muted: true),
                ],
              ),
            ),
            if (price == null) ...[const SizedBox(width: 6), badge],
          ],
        ),
      ),
    );
  }
}
