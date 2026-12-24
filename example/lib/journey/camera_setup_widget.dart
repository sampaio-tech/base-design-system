import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'breakfast_scene_widget.dart';
import 'camera_art_widget.dart';
import 'concept_widget.dart';
import 'copy.dart';
import 'macro_onboarding_widget.dart';

@immutable
sealed class CameraAppearance {
  const CameraAppearance();

  static BaseThemeData theme(BuildContext context) {
    final base = BaseThemeWidget.of(context);
    return base.brightness == Brightness.dark
        ? BaseDarkThemeData(
            typography: base.typography,
            colors: const BaseDarkColors(
              backgroundPrimary: Color(0xff13101d),
              backgroundSecondary: Color(0xff292337),
              backgroundTertiary: Color(0xff2f2347),
              contentPrimary: Color(0xfffaf8ff),
              contentSecondary: Color(0xffc7c1d5),
              contentInverse: Color(0xff221242),
              borderOpaque: Color(0xff383244),
              borderSelected: Color(0xff837b96),
              accent: Color(0xffc2acff),
              focus: Color(0xff98bcff),
            ),
          )
        : BaseLightThemeData(
            typography: base.typography,
            colors: const BaseLightColors(
              backgroundSecondary: Color(0xfff2eff7),
              backgroundTertiary: Color(0xfff1ebff),
              contentPrimary: Color(0xff191329),
              contentSecondary: Color(0xff565063),
              borderOpaque: Color(0xffe6e1ed),
              borderSelected: Color(0xff787286),
              accent: Color(0xff6030cc),
              focus: Color(0xff254bc7),
            ),
          );
  }
}

typedef MealPortion = ({String name, String amount});

final class CameraSetupWidget extends StatelessWidget {
  const CameraSetupWidget({
    super.key,
    required this.page,
    required this.concept,
    required this.section,
    required this.title,
    required this.description,
    required this.primary,
    required this.secondary,
    required this.selected,
    required this.onToggle,
    required this.onPrevious,
    required this.onNext,
    required this.onExit,
    required this.portions,
    required this.onEdit,
  }) : assert(page == 1 || page == 11 || page == 12);

  final int page;
  final Camera concept;
  final String section, title, description, primary;
  final String? secondary;
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  final VoidCallback onPrevious, onNext, onExit;
  final List<MealPortion> portions;
  final void Function(int, String, String) onEdit;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final theme = CameraAppearance.theme(context);
    final colors = theme.colors;
    final welcome = page == 1;
    final preferences = page == 11;
    final compact = MediaQuery.sizeOf(context).width < 365;
    final enlarged = MediaQuery.textScalerOf(context).scale(16) > 19;
    final progress = '$page ${copy.ofWord} 12';
    final labels = preferences
        ? copy.diarySettings.split(';')
        : const <String>[];
    final hints = preferences
        ? copy.diarySettingHints.split(';')
        : const <String>[];
    return BaseThemeWidget(
      data: theme,
      child: BaseScaffoldWidget(
        minimum: EdgeInsets.fromLTRB(20, 46, 20, preferences ? 38 : 36),
        header: welcome
            ? ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    const CameraArtWidget.welcome(size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        concept.title,
                        style: MacroAppearance.type(
                          25,
                          30,
                          colors.contentPrimary,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Row(
                children: [
                  Transform.translate(
                    offset: Offset(
                      Directionality.of(context) == TextDirection.ltr
                          ? -10
                          : 10,
                      0,
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        actionIconTheme: ActionIconThemeData(
                          backButtonIconBuilder: (context) =>
                              const BaseIconWidget(BaseIconData.back, size: 36),
                        ),
                      ),
                      child: BackButton(onPressed: onPrevious),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: LinearProgressIndicator(
                      semanticsLabel: progress,
                      value: page / 12,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                      color: colors.accent,
                      backgroundColor: colors.borderOpaque,
                    ),
                  ),
                  const SizedBox(width: 14),
                  ExcludeSemantics(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 72,
                        maxWidth: 125,
                      ),
                      child: Text(
                        progress,
                        textAlign: TextAlign.end,
                        style: MacroAppearance.type(
                          15,
                          20,
                          colors.contentSecondary,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (welcome) ...[
              const SizedBox(height: 14),
              CameraPhotoWidget(photograph: concept.photograph, welcome: true),
              SizedBox(height: compact ? 20 : 26),
            ] else ...[
              const SizedBox(height: 12),
              Text(
                section,
                style: MacroAppearance.type(
                  15,
                  20,
                  colors.accent,
                  weight: FontWeight.w700,
                ),
              ),
              SizedBox(height: preferences ? 12 : 14),
            ],
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: MacroAppearance.type(
                        welcome
                            ? (compact ? 33 : 39)
                            : (compact ? 28 : (preferences ? 32 : 31)),
                        welcome ? (compact ? 38 : 43) : (compact ? 33 : 36),
                        colors.contentPrimary,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (preferences && !enlarged && !compact)
                  const CameraArtWidget.controls(size: 64),
              ],
            ),
            SizedBox(height: welcome || preferences ? 21 : 10),
            Text(
              description,
              style: MacroAppearance.type(
                welcome ? 17 : 16,
                welcome ? 25 : 23,
                colors.contentSecondary,
              ),
            ),
            if (preferences) ...[
              const SizedBox(height: 19),
              for (final (index, label) in labels.indexed) ...[
                if (index > 0)
                  Divider(height: 1, indent: 53, color: colors.borderOpaque),
                DiarySettingWidget(
                  title: label,
                  detail: hints[index],
                  active: selected.contains(index),
                  onToggle: () => onToggle(index),
                  symbol: const [
                    CameraArtWidget.camera(),
                    CameraArtWidget.clipboard(),
                    CameraArtWidget.exercise(),
                  ][index],
                ),
              ],
              const SizedBox(height: 32),
              Container(
                constraints: const BoxConstraints(minHeight: 82),
                decoration: BoxDecoration(
                  color: colors.backgroundTertiary,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const CameraArtWidget.note(),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        copy.manualEntryIsAlwaysAvailable,
                        style: MacroAppearance.type(
                          16,
                          22,
                          colors.contentPrimary,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (page == 12) ...[
              const SizedBox(height: 14),
              CameraPhotoWidget(photograph: concept.photograph),
              const SizedBox(height: 6),
              for (final (index, item) in portions.indexed) ...[
                if (index > 0)
                  Divider(height: 1, indent: 60, color: colors.borderOpaque),
                MealPortionWidget(
                  item: item,
                  photograph: concept.photograph,
                  berries: index == 1,
                  onEdit: () => onEdit(index, item.name, item.amount),
                ),
              ],
              const SizedBox(height: 13),
              const SampleTotalWidget(),
            ],
          ],
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MacroActionWidget(primary, onPressed: onNext),
            if (secondary case final label?) ...[
              const SizedBox(height: 10),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: welcome
                    ? onExit
                    : () => BaseAdaptiveSheetWidget.show<void>(
                        context,
                        preferredHeight: 280,
                        child: const ManualInstructionsWidget(),
                      ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: MacroAppearance.type(
                    16,
                    22,
                    colors.contentPrimary,
                    weight: FontWeight.w700,
                  ).copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class ManualInstructionsWidget extends StatelessWidget {
  const ManualInstructionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            copy.manualHelp,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          copy.manualInstructions,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}

final class DiarySettingWidget extends StatelessWidget {
  const DiarySettingWidget({
    super.key,
    required this.title,
    required this.detail,
    required this.active,
    required this.onToggle,
    required this.symbol,
  });

  final String title, detail;
  final bool active;
  final VoidCallback onToggle;
  final CameraArtWidget symbol;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);
    return Semantics(
      container: true,
      enabled: true,
      toggled: active,
      label: title,
      hint: detail,
      onTap: onToggle,
      excludeSemantics: true,
      child: InkWell(
        onTap: onToggle,
        focusColor: colors.focus.withValues(alpha: .25),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 90),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              symbol,
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: MacroAppearance.type(
                        17,
                        22,
                        colors.contentPrimary,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: MacroAppearance.type(
                        14,
                        19,
                        colors.contentSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: duration,
                curve: Curves.easeOut,
                width: 51,
                height: 31,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: active ? colors.accent : colors.borderSelected,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AnimatedAlign(
                  duration: duration,
                  curve: Curves.easeOut,
                  alignment: active
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? colors.contentInverse : Colors.white,
                    ),
                    child: const SizedBox.square(dimension: 25),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class CameraPhotoWidget extends StatelessWidget {
  const CameraPhotoWidget({
    super.key,
    required this.photograph,
    this.welcome = false,
  });

  final ImageProvider<Object>? photograph;
  final bool welcome;

  @override
  Widget build(BuildContext context) {
    final copy = JourneyCopy.of(context);
    final colors = BaseThemeWidget.of(context).colors;
    return AspectRatio(
      aspectRatio: 350 / (welcome ? 315 : 201),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(welcome ? 22 : 17),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photograph case final provider?)
              BreakfastPhotographWidget(photograph: provider)
            else
              ColoredBox(
                color: colors.backgroundTertiary,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (MediaQuery.textScalerOf(context).scale(16) <= 26)
                        const CameraArtWidget.camera(size: 48),
                      const SizedBox(height: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            copy.missingPhoto,
                            style: MacroAppearance.type(
                              16,
                              22,
                              colors.contentPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (welcome && photograph != null) ...[
              const CustomPaint(painter: CameraFramePainter()),
              PositionedDirectional(
                top: 15,
                start: 15,
                end: 15,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CameraLabelWidget(copy.samplePhoto, camera: true),
                ),
              ),
              PositionedDirectional(
                bottom: 15,
                start: 15,
                end: 15,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: CameraLabelWidget(
                    copy.sampleFoodNames.split(';').first,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class CameraLabelWidget extends StatelessWidget {
  const CameraLabelWidget(this.label, {super.key, this.camera = false});
  final String label;
  final bool camera;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (camera) ...[
          const CameraArtWidget.camera(size: 22),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: MacroAppearance.type(
                14,
                20,
                const Color(0xff191329),
                weight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

final class MealPortionWidget extends StatelessWidget {
  const MealPortionWidget({
    super.key,
    required this.item,
    required this.photograph,
    required this.berries,
    required this.onEdit,
  });

  final MealPortion item;
  final ImageProvider<Object>? photograph;
  final bool berries;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final zoom = berries ? 145.0 : 112.0;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: JourneyCopy.of(context).editPortion(item.name),
      value: item.amount,
      button: true,
      onTap: onEdit,
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              if (photograph case final provider?)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 46,
                    child: Stack(
                      children: [
                        Positioned(
                          width: zoom,
                          height: zoom,
                          left: 23 - zoom * (berries ? .39 : .52),
                          top: 23 - zoom * (berries ? .268 : .59),
                          child: Image(
                            image: provider,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                ColoredBox(color: colors.backgroundSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (photograph != null) const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: MacroAppearance.type(
                        17,
                        22,
                        colors.contentPrimary,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.amount,
                      style: MacroAppearance.type(
                        15,
                        20,
                        colors.contentSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 19,
                backgroundColor: colors.backgroundSecondary,
                child: BaseIconWidget(
                  BaseIconData.edit,
                  size: 21,
                  color: colors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class SampleTotalWidget extends StatelessWidget {
  const SampleTotalWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = BaseThemeWidget.of(context).colors;
    final copy = JourneyCopy.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.backgroundTertiary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                copy.sampleTotal,
                style: MacroAppearance.type(
                  16,
                  22,
                  colors.contentPrimary,
                  weight: FontWeight.w700,
                ),
              ),
              Text(
                '360 kcal',
                style: MacroAppearance.type(
                  22,
                  28,
                  colors.accent,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            copy.fixedTotal,
            style: MacroAppearance.type(14, 20, colors.contentSecondary),
          ),
        ],
      ),
    );
  }
}
