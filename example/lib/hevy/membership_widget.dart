import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';

import 'hevy_stage.dart';
import 'hevy_copy.dart';
import 'member_copy.dart';
import 'member_activity.dart';
import 'member_parts_widget.dart';

final class MembershipWidget extends StatelessWidget {
  const MembershipWidget({
    super.key,
    required this.stage,
    required this.plan,
    required this.onSelect,
    required this.change,
    this.reviewCopy,
    this.sampleTotal,
    this.reviewTotalLabel,
  });
  final HevyPremium stage;
  final Membership plan;
  final ValueChanged<Membership> onSelect;
  final VoidCallback change;
  final (String, String, String, String)? reviewCopy;
  final String? sampleTotal;
  final String? reviewTotalLabel;
  @override
  Widget build(BuildContext context) {
    final copy = MemberCopy.of(context),
        colors = BaseThemeWidget.of(context).colors;
    final index = plan.position;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(
          stage is HevyPlans
              ? copy.choose
              : stage is HevyQuestions
              ? HevyCopy.of(context).entries[stage.position]
              : reviewCopy?.$1 ?? copy.review[index],
          32,
          40,
          bold: true,
          tracking: -1.55,
        ),
        SizedBox(height: reviewCopy == null ? 10 : 16),
        if (stage is HevyPlans) ...[
          for (final (i, label) in copy.features.indexed) ...[
            GymLineWidget(
              emphasized: true,
              icon: const [
                Icons.fitness_center,
                Icons.bar_chart,
                Icons.track_changes,
              ][i],
              title: label,
            ),
            if (i < 2) const Divider(height: 1),
          ],
          RadioGroup<Membership>(
            groupValue: plan,
            onChanged: (value) {
              if (value != null) onSelect(value);
            },
            child: Column(
              children: [
                for (final choice in Membership.choices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MergeSemantics(
                      child: Semantics(
                        selected: choice == plan,
                        child: Material(
                          animationDuration:
                              MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : BaseMotion.short.duration,
                          color: choice == plan
                              ? colors.backgroundPrimary
                              : colors.backgroundSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: choice == plan
                                ? BorderSide(
                                    color: colors.contentPrimary,
                                    width: 2,
                                  )
                                : BorderSide.none,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => onSelect(choice),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                16,
                                9,
                                3,
                                9,
                              ),
                              child: GymLineWidget(
                                emphasized: true,
                                iconSize: 36,
                                icon: const [
                                  Icons.schedule,
                                  Icons.star,
                                  Icons.bolt,
                                ][choice.position],
                                title: copy.plans[choice.position],
                                detail:
                                    '${copy.prices[choice.position]} ${copy.periods[choice.position]}',
                                trailing: Transform.scale(
                                  scale: 1.36,
                                  transformHitTests: false,
                                  child: Radio<Membership>(
                                    value: choice,
                                    visualDensity: VisualDensity.standard,
                                    side: BorderSide(
                                      color: choice == plan
                                          ? colors.contentPrimary
                                          : colors.contentSecondary,
                                      width: 2,
                                    ),
                                    backgroundColor: WidgetStatePropertyAll(
                                      choice == plan
                                          ? colors.contentPrimary
                                          : Colors.transparent,
                                    ),
                                    innerRadius: const WidgetStatePropertyAll(
                                      4,
                                    ),
                                    activeColor: colors.backgroundPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ] else if (stage is HevyQuestions) ...[
          const SizedBox(height: 6),
          JourneyTextWidget(copy.included, 22, 30, bold: true),
          const SizedBox(height: 10),
          JourneyTextWidget(copy.benefits, 16, 23, muted: true, tracking: -.18),
          for (final (index, question) in copy.questions.indexed) ...[
            QuestionWidget(
              question: question,
              answer: copy.answers[index],
              icon: const [
                Icons.schedule,
                Icons.payments,
                Icons.description,
                Icons.check_circle,
              ][index],
            ),
            if (index < 3) const Divider(height: 1),
          ],
          const SizedBox(height: 22),
          MemberNoteWidget(copy.free, icon: Icons.star),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                GymLineWidget(
                  icon: Icons.star,
                  title: copy.plan[index],
                  emphasized: sampleTotal != null,
                  trailing: Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: JourneyTextWidget(
                        copy.prices[index],
                        16,
                        21,
                        strong: sampleTotal != null,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                GymLineWidget(
                  icon: reviewCopy == null || sampleTotal != null
                      ? Icons.payments
                      : Icons.check_circle,
                  title: reviewTotalLabel ?? sampleTotal ?? copy.total,
                  emphasized: sampleTotal != null,
                  trailing: Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: JourneyTextWidget(
                        copy.prices[index],
                        16,
                        21,
                        strong: sampleTotal != null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          JourneyTextWidget(reviewCopy?.$2 ?? copy.renew, 22, 30, bold: true),
          const SizedBox(height: 10),
          JourneyTextWidget(
            reviewCopy?.$3 ?? copy.details[index],
            16,
            23,
            muted: true,
            tracking: -.2,
          ),
          const SizedBox(height: 27),
          MemberNoteWidget(
            reviewCopy?.$4 ??
                (plan is LifetimeMembership ? copy.answers[1] : copy.cancel),
            icon: Icons.description,
          ),
          TextButton(
            onPressed: change,
            child: Text(
              copy.change,
              style: TextStyle(
                color: colors.contentPrimary,
                decoration: TextDecoration.underline,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

final class QuestionWidget extends StatefulWidget {
  const QuestionWidget({
    super.key,
    required this.question,
    required this.answer,
    required this.icon,
  });
  final String question, answer;
  final IconData icon;
  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

final class _QuestionWidgetState extends State<QuestionWidget> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) => Semantics(
    expanded: expanded,
    child: AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : BaseMotion.short.duration,
      alignment: Alignment.topCenter,
      child: GymLineWidget(
        icon: widget.icon,
        title: widget.question,
        detail: expanded ? widget.answer : null,
        trailing: Icon(
          expanded ? Icons.expand_less : Icons.chevron_right,
          size: 18,
        ),
        onTap: () => setState(() => expanded = !expanded),
      ),
    ),
  );
}
