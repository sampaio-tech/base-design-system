import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/copy.dart';
import '../journey/journey_widget.dart';
import 'gym_stage.dart';
import 'gym_media_widget.dart';
import 'training_media_widget.dart';
import 'report_copy.dart';

final class GymSubscriptionWidget extends StatelessWidget {
  const GymSubscriptionWidget({
    super.key,
    required this.stage,
    required this.photo,
    required this.plan,
    required this.onSelect,
    required this.onOpen,
    required this.onClose,
    required this.onBack,
    required this.onExplain,
    required this.style,
  });
  final GymSubscription stage;
  final ImageProvider<Object>? photo;
  final Subscription plan;
  final ValueChanged<Subscription> onSelect;
  final ValueChanged<GymTraining> onOpen;
  final VoidCallback onClose, onBack;
  final ValueChanged<String> onExplain;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final report = ReportCopy.of(context);
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final padding = MediaQuery.paddingOf(context);
    final offer = stage is GymOffer;
    final compare = stage is GymCompare;
    final yearly = plan is Annual;
    final label = offer
        ? report.accept
        : yearly
        ? report.subscribe
        : report.subscribeMonthly;
    const icons = [
      Icons.fitness_center,
      Icons.bar_chart,
      Icons.track_changes,
      Icons.monitor_heart,
      Icons.star,
    ];
    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          padding.top.clamp(47, double.infinity),
          20,
          padding.bottom.clamp(offer ? 15 : 14, double.infinity),
        ),
        child: CustomScrollView(
          key: ValueKey(stage),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (offer)
                        BackButton(onPressed: onBack)
                      else
                        IconButton(
                          tooltip: compare ? report.pro : report.compare,
                          alignment: AlignmentDirectional.centerStart,
                          padding: EdgeInsets.zero,
                          onPressed: () => onOpen(
                            compare ? const GymPremium() : const GymCompare(),
                          ),
                          icon: const GymIconWidget(Icons.star, size: 30),
                        ),
                      Expanded(
                        child: JourneyTextWidget(
                          report.pro,
                          20,
                          25,
                          bold: true,
                          center: true,
                          tracking: -.6,
                        ),
                      ),
                      CloseButton(
                        onPressed: offer
                            ? onClose
                            : () => onOpen(const GymOffer()),
                      ),
                    ],
                  ),
                  SizedBox(height: offer ? 15 : 17),
                  if (offer) ...[
                    WorkoutPictureWidget(
                      image: photo,
                      height: 178,
                      title: report.annual,
                    ),
                    const SizedBox(height: 14),
                    JourneyTextWidget(
                      report.offer,
                      33,
                      39,
                      bold: true,
                      tracking: -1.4,
                    ),
                    const SizedBox(height: 16),
                    JourneyTextWidget(report.example, 14, 20, muted: true),
                    JourneyTextWidget(
                      report.special,
                      44,
                      51,
                      bold: true,
                      tracking: -1.9,
                    ),
                    JourneyTextWidget(report.equivalent, 14, 20, muted: true),
                    const SizedBox(height: 18),
                    JourneyTextWidget(report.terms, 16, 23, muted: true),
                    const SizedBox(height: 0),
                    GymLegalWidget(short: true, onExplain: onExplain),
                  ] else ...[
                    if (!compare) ...[
                      InkWell(
                        onTap: () => onOpen(const GymCompare()),
                        child: Semantics(
                          label: report.compare,
                          button: true,
                          child: const PremiumBannerWidget(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    JourneyTextWidget(
                      compare ? report.compare : report.more,
                      33,
                      39,
                      bold: true,
                      tracking: compare ? -1.38 : -1.73,
                    ),
                    SizedBox(height: compare ? 15 : 12),
                    if (compare)
                      BaseComparisonWidget(
                        heading: BaseComparisonHeading(
                          label: JourneyTextWidget(
                            copy.features,
                            14,
                            20,
                            strong: true,
                          ),
                          first: JourneyTextWidget(
                            copy.free,
                            14,
                            20,
                            strong: true,
                          ),
                          second: const JourneyTextWidget(
                            'Premium',
                            14,
                            20,
                            strong: true,
                          ),
                        ),
                        features: [
                          for (final (i, name) in report.features.indexed)
                            BaseComparisonFeature(
                              semanticLabel: copy.featureAvailability(
                                name,
                                i < 2,
                              ),
                              leading: GymIconWidget(icons[i], size: 22),
                              label: JourneyTextWidget(
                                name,
                                14,
                                20,
                                tracking: -.3,
                              ),
                              first: Icon(
                                i < 2 ? Icons.check : Icons.remove,
                                size: 16,
                                color: colors.contentPrimary,
                              ),
                              second: Icon(
                                Icons.check_circle,
                                size: 20,
                                color: colors.positive,
                              ),
                            ),
                        ],
                      )
                    else
                      for (final (i, name) in report.features.indexed.skip(
                        2,
                      )) ...[
                        if (i > 2) const Divider(height: 1),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 41),
                          child: Row(
                            children: [
                              GymIconWidget(icons[i], size: 30),
                              const SizedBox(width: 12),
                              Expanded(
                                child: JourneyTextWidget(
                                  name,
                                  16,
                                  21,
                                  tracking: -.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    SizedBox(height: compare ? 19 : 18),
                    BasePlanSelectorWidget<Subscription>(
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
                          report.month,
                          14,
                          19,
                          muted: true,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 14),
                  if (!offer) ...[
                    JourneyTextWidget(
                      yearly ? report.renew : report.monthly,
                      14,
                      19,
                      muted: true,
                      center: true,
                      tracking: -.4,
                    ),
                    const SizedBox(height: 14),
                  ],
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.contentPrimary,
                      foregroundColor: colors.contentInverse,
                      minimumSize: Size(0, offer ? 56 : 54),
                      textStyle: style,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => onExplain(label),
                    child: Text(label, textAlign: TextAlign.center),
                  ),
                  if (offer)
                    TextButton(
                      onPressed: onClose,
                      child: Text(
                        report.skip,
                        style: TextStyle(
                          color: colors.contentPrimary,
                          decoration: TextDecoration.underline,
                          fontSize: 15,
                        ),
                      ),
                    )
                  else
                    GymLegalWidget(short: false, onExplain: onExplain),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class GymLegalWidget extends StatelessWidget {
  const GymLegalWidget({
    super.key,
    required this.short,
    required this.onExplain,
  });
  final bool short;
  final ValueChanged<String> onExplain;
  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: short ? 19 : 8,
      children: [
        for (final name in [
          short ? ReportCopy.of(context).restore : copy.restore,
          copy.terms,
          copy.privacy,
        ])
          TextButton(
            onPressed: () => onExplain(name),
            child: Text(
              name,
              style: TextStyle(
                fontFamily: 'UberMoveText-Medium',
                fontFamilyFallback: const ['Inter'],
                fontSize: 13,
                letterSpacing: -.24,
                color: BaseThemeWidget.of(context).colors.contentPrimary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
      ],
    );
  }
}

final class PremiumBannerWidget extends StatelessWidget {
  const PremiumBannerWidget({super.key});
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
                Row(
                  children: [
                    Expanded(child: Container(color: const Color(0xff6d9ef7))),
                    Expanded(child: Container(color: const Color(0xffd9e9ff))),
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
                    child: const Center(
                      child: GymIconWidget(Icons.track_changes, size: 82),
                    ),
                  ),
                ),
                const PositionedDirectional(
                  start: 152,
                  end: 0,
                  top: 67,
                  bottom: 0,
                  child: ColoredBox(color: Color(0x12000000)),
                ),
                const PositionedDirectional(
                  start: 14,
                  top: 16,
                  child: BadgeLabelWidget(
                    label: 'Premium',
                    icon: Icons.star,
                    angle: -.14,
                  ),
                ),
                PositionedDirectional(
                  end: 12,
                  bottom: 12,
                  child: BadgeLabelWidget(
                    label: ReportCopy.of(context).features[3],
                    icon: Icons.monitor_heart,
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
