import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../gym/gym_media_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../strong/strong_tools_widget.dart';
import 'server_copy.dart';
import 'server_stage.dart';
import 'server_parts_widget.dart';
import '../gym/training_banner_widget.dart';
import '../hevy/hevy_flow_widget.dart';
import '../strong/strong_entry_widget.dart';

final class ServiceSetupWidget extends StatelessWidget {
  const ServiceSetupWidget({
    super.key,
    required this.stage,
    required this.job,
    required this.book,
    required this.photos,
    required this.profile,
    required this.fields,
    required this.reminder,
    required this.choose,
    required this.connect,
    required this.setTime,
    required this.toggle,
  });
  final ServerStage stage;
  final ServiceJob job;
  final ShiftBook book;
  final ServerPhotos? photos;
  final int profile;
  final Set<int> fields;
  final ReminderPreference reminder;
  final ValueChanged<int> choose;
  final ValueChanged<String> connect;
  final VoidCallback setTime, toggle;
  @override
  Widget build(BuildContext context) {
    final copy = ServerCopy.of(context), index = stage.position - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stage is ServerWelcome) ...[
          TrainingBannerWidget(
            center: Icons.payments,
            first: Icons.schedule,
            last: Icons.bar_chart,
            firstTitle: '6 ${copy.hours}',
            lastTitle: copy.money(26000),
            palette: const (Color(0xff4dc39b), Color(0xffbff2df)),
          ),
          const SizedBox(height: 22),
          JourneyTextWidget(copy.headline, 40, 42, bold: true, tracking: -2),
          const SizedBox(height: 13),
          JourneyTextWidget(copy.intro, 16, 23, muted: true, tracking: -.23),
          const SizedBox(height: 14),
          StrongPanelWidget(vertical: 34, child: ServiceSummaryWidget(book)),
        ] else if (stage is ServerAccount) ...[
          TrainingBannerWidget(
            center: Icons.description,
            first: Icons.payments,
            last: Icons.check_circle,
            firstTitle: copy.entries[const ServerTips().position],
            lastTitle: 'Backup',
          ),
          const SizedBox(height: 15),
          JourneyTextWidget(copy.account, 33, 36, bold: true, tracking: -1.5),
          const SizedBox(height: 13),
          JourneyTextWidget(
            copy.accountHint,
            16,
            23,
            muted: true,
            tracking: -.3,
          ),
          const SizedBox(height: 24),
          AccountChoicesWidget(
            google: photos?.google,
            facebook: photos?.facebook,
            connect: connect,
          ),
        ] else if (stage is ServerReminders) ...[
          JourneyTextWidget(copy.remember, 33, 36, bold: true, tracking: -1.5),
          const SizedBox(height: 18),
          Semantics(
            button: true,
            enabled: reminder.enabled,
            child: AmountWidget(
              copy.alert,
              copy.time(reminder.minute),
              onTap: reminder.enabled ? setTime : null,
            ),
          ),
          const SizedBox(height: 19),
          HevyPermissionWidget(
            icon: Icons.schedule,
            title: copy.prompt,
            detail: copy.reminderDemo,
            enabled: reminder.enabled,
            onChange: (_) => toggle(),
          ),
          const SizedBox(height: 19),
          ServiceHeadingWidget(copy.days),
          const SizedBox(height: 11),
          for (final (i, label) in copy.groups.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            BaseChoiceTileWidget(
              leading: GymIconWidget(
                const [Icons.local_cafe, Icons.star, Icons.description][i],
              ),
              title: JourneyTextWidget(label, 16, 22),
              multiple: true,
              selected: reminder.groups.contains(i),
              onTap: reminder.enabled ? () => choose(i) : null,
            ),
          ],
          if (!reminder.canSave) MemberNoteWidget(copy.chooseDays),
        ] else ...[
          JourneyTextWidget(
            copy.steps[index],
            33,
            36,
            bold: true,
            tracking: -1.6,
          ),
          const SizedBox(height: 13),
          JourneyTextWidget(
            copy.guides[index],
            16,
            23,
            muted: true,
            tracking: -.4,
          ),
          SizedBox(
            height: stage is ServerProfile
                ? 26
                : stage is ServerFields
                ? 24
                : 23,
          ),
          if (stage is ServerProfile)
            for (final (i, label) in copy.jobs.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              BaseChoiceTileWidget(
                leading: GymIconWidget(
                  const [
                    Icons.local_cafe,
                    Icons.directions_run,
                    Icons.star,
                    Icons.fitness_center,
                    Icons.description,
                  ][i],
                ),
                title: JourneyTextWidget(label, 16, 22),
                multiple: false,
                selected: profile == i,
                onTap: () => choose(i),
              ),
            ]
          else if (stage is ServerFields) ...[
            for (final (i, label) in copy.fields.indexed) ...[
              if (i > 0) const Divider(height: 1),
              HevyPermissionWidget(
                icon: const [
                  Icons.payments,
                  Icons.credit_card,
                  Icons.schedule,
                  Icons.description,
                  Icons.directions_run,
                ][i],
                title: label,
                detail: copy.hints[i],
                enabled: fields.contains(i),
                onChange: (_) => choose(i),
              ),
            ],
            if (!fields.any((index) => index < 3))
              MemberNoteWidget(copy.requireSource)
            else if (!fields.contains(2))
              MemberNoteWidget(copy.tipsOnly),
          ] else ...[
            for (final (i, label) in copy.settings.indexed) ...[
              if (i > 0) const Divider(height: 1),
              ServiceLineWidget(
                const [
                  Icons.local_cafe,
                  Icons.description,
                  Icons.schedule,
                  Icons.bar_chart,
                  Icons.payments,
                ][i],
                label,
                value: [
                  job.location,
                  job.role,
                  copy.money(job.rate, precise: true),
                  copy.cycle[job.cycle],
                  'Real (R\$)',
                ][i],
                arrow: true,
                onTap: () => choose(i),
              ),
            ],
            const SizedBox(height: 22),
            MemberNoteWidget(
              fields.contains(2) ? copy.jobHint(job.rate) : copy.tipsOnly,
              icon: Icons.check_circle,
            ),
          ],
        ],
      ],
    );
  }
}
