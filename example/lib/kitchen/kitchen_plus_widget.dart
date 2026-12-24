import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import '../journey/copy.dart';
import 'kitchen_data.dart';
import 'kitchen_copy.dart';
import 'kitchen_parts_widget.dart';

final class KitchenPlusWidget extends StatelessWidget {
  const KitchenPlusWidget({
    super.key,
    required this.stage,
    required this.photos,
    required this.trial,
    required this.setTrial,
    required this.plan,
    required this.setPlan,
    required this.reminder,
    required this.toggle,
    required this.open,
  });
  final KitchenStage stage;
  final KitchenPhotos? photos;
  final int trial;
  final ValueChanged<int> setTrial;
  final Subscription plan;
  final ValueChanged<Subscription> setPlan;
  final bool reminder;
  final VoidCallback toggle;
  final ValueChanged<KitchenStage> open;
  @override
  Widget build(BuildContext context) {
    final c = KitchenCopy.of(context),
        j = JourneyCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final picker = stage is TrialPicker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stage is TrialExplainer) ...[
          KitchenHeadingWidget(c.unlimited, large: true),
          const SizedBox(height: 20),
          KitchenHeadingWidget(c.how),
          const SizedBox(height: 27),
          BaseTimelineWidget(
            steps: [
              for (final (i, label) in c.steps.indexed)
                BaseTimelineStep(
                  marker: ProfileIconWidget(
                    [Icons.camera_alt, Icons.bar_chart, Icons.description][i],
                    size: 26,
                  ),
                  markerColor: const Color(0xffd6e6ff),
                  title: JourneyTextWidget(
                    label,
                    18,
                    23,
                    bold: true,
                    tracking: -.52,
                  ),
                  description: JourneyTextWidget(
                    c.details[i],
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
                    label: j.total,
                    amount: j.zero,
                    emphasized: true,
                  ),
                  const SizedBox(height: 24),
                  TrialChargeWidget(label: j.after, amount: j.year),
                ],
              ),
            ),
          ),
        ] else ...[
          if (picker)
            ProductStripWidget(photos)
          else
            DishPhotoWidget(
              const Salmon(),
              photos,
              height: 158,
              label: 'ReciMe Plus',
              icon: Icons.star,
            ),
          const SizedBox(height: 16),
          KitchenHeadingWidget(picker ? c.test : c.keep, large: true),
          const SizedBox(height: 14),
          if (picker)
            for (final (i, title) in c.offers.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OptionWidget(
                  title: title,
                  detail: c.renew,
                  icon: i == 0 ? Icons.star : Icons.description,
                  selected: trial == i,
                  onTap: () => setTrial(i),
                ),
              )
          else ...[
            JourneyTextWidget(c.weekly, 16, 23, muted: true),
            const SizedBox(height: 16),
            PlansWidget(plan: plan, onSelect: setPlan),
          ],
          if (plan is Annual || picker)
            ProfileLineWidget(
              title: c.reminder,
              detail: c.twoDays,
              icon: Icons.description,
              active: reminder,
              onTap: toggle,
            ),
          if (picker)
            TextButton(
              onPressed: () => open(const KitchenPlans()),
              child: Text(
                c.allPlans,
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  color: colors.contentPrimary,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
