import '../journey/fonts.dart';
import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import '../gym/training_media_widget.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import '../journey/copy.dart';
import 'hevy_stage.dart';
import 'hevy_copy.dart';

final class HevyGroupWidget extends StatelessWidget {
  const HevyGroupWidget({super.key, required this.onOpen});
  final ValueChanged<HevyStage> onOpen;
  @override
  Widget build(BuildContext context) {
    final copy = HevyCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BaseSectionHeaderWidget(title: 'Hevy'),
        Text(copy.demo, style: Theme.of(context).textTheme.bodySmall),
        for (final stage in const [
          HevyWelcome(),
          HevySets(),
          HevyFeed(),
          HevyTrain(),
          HevyProfile(),
          HevyPlans(),
        ])
          FilledButton.tonal(
            key: ValueKey(stage),
            onPressed: () => onOpen(stage),
            child: Text(copy.entries[stage.position]),
          ),
        ExpansionTile(
          key: const PageStorageKey('hevy'),
          tilePadding: EdgeInsets.zero,
          title: Text(JourneyCopy.of(context).screenIndex),
          children: [
            for (final (index, stage) in HevyStage.order.indexed)
              ListTile(
                key: ValueKey('hevy/screen/$index'),
                leading: Text('${index + 1}'),
                title: Text(copy.entries[index]),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(stage),
              ),
          ],
        ),
      ],
    );
  }
}

final class HevyWelcomeWidget extends StatelessWidget {
  const HevyWelcomeWidget({
    super.key,
    required this.image,
    this.providerIcon,
    required this.onContinue,
    required this.onExplain,
  });
  final ImageProvider<Object>? image, providerIcon;
  final VoidCallback onContinue;
  final ValueChanged<String> onExplain;
  @override
  Widget build(BuildContext context) {
    final copy = HevyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkoutPictureWidget(image: image, height: 246, title: copy.hero),
        const SizedBox(height: 24),
        for (final (index, label) in copy.providers.indexed) ...[
          if (index != 0) const SizedBox(height: 12),
          BasePressButtonWidget(
            style: FilledButton.styleFrom(
              backgroundColor: index == 0
                  ? colors.contentPrimary
                  : index == 1 && !dark
                  ? colors.backgroundPrimary
                  : colors.backgroundSecondary,
              foregroundColor: index == 0
                  ? colors.contentInverse
                  : colors.contentPrimary,
              minimumSize: const Size(0, 55),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: index == 1
                    ? BorderSide(color: colors.borderOpaque)
                    : BorderSide.none,
              ),
              textStyle: const TextStyle(
                fontFamily: 'UberMoveText-Medium',
                fontFamilyFallback: ['Inter'],
                fontWeight: FontWeight.w500,
                fontSize: 17,
              ),
            ),
            onPressed: index == 2 ? onContinue : () => onExplain(label),
            child: Row(
              children: [
                if (index == 1 && providerIcon != null)
                  Image(
                    image: providerIcon!,
                    width: 25,
                    height: 25,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, trace) =>
                        const Icon(Icons.account_circle_outlined, size: 24),
                  )
                else
                  Icon(
                    const [
                      Icons.apple,
                      Icons.account_circle_outlined,
                      Icons.mail_outline,
                    ][index],
                    size: index == 0 ? 28 : 26,
                  ),
                Expanded(child: Text(label, textAlign: TextAlign.center)),
                SizedBox(
                  width: index == 0
                      ? 28
                      : index == 1 && providerIcon != null
                      ? 25
                      : 26,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => onExplain(copy.signIn),
          child: Text.rich(
            TextSpan(
              text: '${copy.existing} ',
              children: [
                TextSpan(
                  text: copy.signIn,
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'UberMoveText-Medium',
              fontFamilyFallback: const ['Inter'],
              fontWeight: FontWeight.w500,
              color: colors.contentPrimary,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}

final class HevyRegistrationWidget extends StatelessWidget {
  const HevyRegistrationWidget({
    super.key,
    required this.email,
    required this.password,
    required this.username,
    required this.error,
    required this.onUpdate,
    required this.onSubmit,
  });
  final TextEditingController email, password, username;
  final int? error;
  final ValueChanged<String> onUpdate;
  final VoidCallback onSubmit;
  @override
  Widget build(BuildContext context) {
    final copy = HevyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(copy.profile, 33, 36, bold: true, tracking: -1.38),
        for (final (i, controller) in [email, password, username].indexed) ...[
          SizedBox(height: i == 0 ? 23 : 20),
          JourneyTextWidget(copy.fields[i], 22, 28, bold: true, tracking: -.68),
          const SizedBox(height: 12),
          Semantics(
            label: copy.fields[i],
            child: TextField(
              controller: controller,
              obscureText: i == 1,
              enableSuggestions: false,
              autocorrect: false,
              autofillHints: null,
              keyboardType: i == 0
                  ? TextInputType.emailAddress
                  : i == 1
                  ? TextInputType.visiblePassword
                  : TextInputType.text,
              textInputAction: i == 2
                  ? TextInputAction.done
                  : TextInputAction.next,
              onChanged: onUpdate,
              onSubmitted: i == 2 ? (_) => onSubmit() : null,
              style: TextStyle(
                color: colors.contentSecondary,
                fontSize: 16,
                fontFamily: 'UberMoveText-Regular',
                fontFamilyFallback: const ['Inter'],
                height: 1.25,
                letterSpacing: -.2,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: colors.backgroundSecondary,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 14,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 43,
                  minHeight: 46,
                ),
                prefixIcon: Icon(
                  const [
                    Icons.notes,
                    Icons.star_border,
                    Icons.person_outline,
                  ][i],
                  size: 20,
                  color: colors.contentSecondary,
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(28),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: colors.contentPrimary,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        HevyNoticeWidget(
          message: error == null ? copy.valid : copy.errors[error!],
          error: error != null,
        ),
      ],
    );
  }
}

final class HevyNoticeWidget extends StatelessWidget {
  const HevyNoticeWidget({
    super.key,
    required this.message,
    this.error = false,
  });
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      decoration: BoxDecoration(
        color: BaseThemeWidget.of(context).colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: 20),
              ),
              Icon(
                error ? Icons.error : Icons.check_circle,
                color: error
                    ? BaseThemeWidget.of(context).colors.negative
                    : const Color(0xff00875a),
                size: 28,
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: JourneyTextWidget(
              message,
              14,
              20,
              muted: true,
              tracking: -.28,
            ),
          ),
        ],
      ),
    ),
  );
}

final class HevyUnitsWidget extends StatelessWidget {
  const HevyUnitsWidget({
    super.key,
    required this.state,
    required this.onChange,
  });
  final TrainingIntroduction state;
  final ValueChanged<TrainingIntroduction> onChange;
  @override
  Widget build(BuildContext context) {
    final copy = HevyCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyTextWidget(
          copy.units,
          usesDisplayFallback ? 32 : 33,
          36,
          bold: true,
          tracking: usesDisplayFallback ? -1.55 : -1.45,
        ),
        for (final (index, selected) in [
          state.pounds,
          state.miles,
          state.inches,
        ].indexed) ...[
          SizedBox(height: index == 0 ? 23 : 18),
          JourneyTextWidget(
            copy.unitNames[index],
            22,
            28,
            bold: true,
            tracking: usesDisplayFallback ? -.91 : -.65,
          ),
          const SizedBox(height: 14),
          TrainingSegmentsWidget(
            labels: [
              const ['kg', 'lb'],
              const ['km', 'mi'],
              ['cm', copy.inch],
            ][index],
            index: selected ? 1 : 0,
            onSelect: (value) => onChange(switch (index) {
              0 => state.change(pounds: value == 1),
              1 => state.change(miles: value == 1),
              _ => state.change(inches: value == 1),
            }),
          ),
        ],
        const SizedBox(height: 9),
        ProfileNoteWidget(
          text: copy.unitHelp,
          icon: Icons.description,
          tracking: -.35,
        ),
      ],
    );
  }
}
