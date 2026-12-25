import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../gym/training_media_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_copy.dart';
import 'kitchen_parts_widget.dart';

final class RecipeSheetWidget extends StatefulWidget {
  const RecipeSheetWidget({
    super.key,
    required this.post,
    this.lesson = false,
    required this.original,
    required this.photos,
    required this.back,
    required this.open,
    required this.option,
    required this.explain,
    required this.style,
  });
  final bool post, original, lesson;
  final KitchenPhotos? photos;
  final VoidCallback back, open;
  final ValueChanged<int> option;
  final ValueChanged<String> explain;
  final TextStyle style;

  @override
  State<RecipeSheetWidget> createState() => _RecipeSheetWidgetState();
}

final class _RecipeSheetWidgetState extends State<RecipeSheetWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => present());
  }

  Future<void> present() async {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final bottom = (38.0 - MediaQuery.paddingOf(context).bottom).clamp(
      0.0,
      38.0,
    );
    await BaseAdaptiveSheetWidget.show<void>(
      context,
      useRootNavigator: false,
      preferredHeight: widget.post ? (widget.original ? 320 : 363) : 440,
      barrierColor: Colors.black.withValues(alpha: .46),
      materialHandle: const RecipeHandleWidget(),
      padding: EdgeInsets.fromLTRB(16, 30, 16, bottom),
      usePrimarySurface: true,
      child: RecipeOptionsWidget(sheet: widget),
    );
    if (mounted && ModalRoute.of(context)?.isCurrent == true) widget.back();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post,
        original = widget.original,
        photos = widget.photos;
    final colors = BaseThemeWidget.of(context).colors,
        c = KitchenCopy.of(context);
    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      body: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 47, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (post) ...[
                        Row(
                          children: [
                            const BackButton(),
                            Expanded(
                              child: JourneyTextWidget(
                                c.entries[15],
                                20,
                                25,
                                bold: true,
                                center: true,
                              ),
                            ),
                            const Icon(Icons.favorite_border),
                          ],
                        ),
                        Row(
                          children: [
                            const ProfileIconWidget(Icons.rice_bowl),
                            const SizedBox(width: 12),
                            Expanded(child: KitchenHeadingWidget(c.home)),
                          ],
                        ),
                        const SizedBox(height: 31),
                        DishPhotoWidget(
                          const Pasta(),
                          photos,
                          height: original ? 293 : 240,
                          label: '20 min',
                        ),
                        const SizedBox(height: 19),
                        KitchenHeadingWidget(c.dishes.first),
                      ] else ...[
                        const Row(
                          children: [
                            Expanded(
                              child: JourneyTextWidget(
                                'ReciMe',
                                26,
                                48,
                                bold: true,
                              ),
                            ),
                            Icon(Icons.add),
                          ],
                        ),
                        const SizedBox(height: 20),
                        KitchenHeadingWidget(c.entries[12]),
                        const SizedBox(height: 20),
                        DishGridWidget(
                          const [Pasta(), Pizza()],
                          photos,
                          (_) {},
                          height: 128,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class RecipeOptionsWidget extends StatelessWidget {
  const RecipeOptionsWidget({super.key, required this.sheet});
  final RecipeSheetWidget sheet;
  @override
  Widget build(BuildContext context) {
    final post = sheet.post,
        original = sheet.original,
        photos = sheet.photos,
        open = sheet.open,
        option = sheet.option,
        explain = sheet.explain,
        style = sheet.style;
    final colors = BaseThemeWidget.of(context).colors,
        c = KitchenCopy.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitchenHeadingWidget(
          sheet.lesson
              ? c.exampleLabel
              : post
              ? c.send
              : c.add,
        ),
        const SizedBox(height: 12),
        if (post) ...[
          DishRowWidget(
            const Pasta(),
            photos,
            divider: false,
            onTap: open,
            action: IconButton(
              onPressed: open,
              icon: const Icon(Icons.send_outlined),
            ),
          ),
          const SizedBox(height: 16),
          RecipeShareTargetsWidget(
            original: original,
            labels: c.apps,
            onSelect: (i) => i == 1 ? open() : explain(c.apps[i]),
          ),
          SizedBox(height: original ? 14 : 21),
          MemberActionWidget(
            sheet.lesson ? c.reviewExample : c.open,
            style: style,
            onPressed: open,
          ),
        ] else
          for (final (i, label) in c.options.indexed)
            InkWell(
              onTap: () => option(i),
              child: Container(
                constraints: const BoxConstraints(minHeight: 66),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.borderOpaque, width: .6),
                  ),
                ),
                child: Row(
                  children: [
                    Transform.rotate(
                      angle: i == 0 ? -.65 : 0,
                      child: Icon(
                        [
                          Icons.send_outlined,
                          Icons.camera_alt_outlined,
                          Icons.bookmark_border,
                          Icons.notes,
                          Icons.edit_outlined,
                        ][i],
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(child: JourneyTextWidget(label, 16, 22)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

final class RecipeShareTargetsWidget extends StatelessWidget {
  const RecipeShareTargetsWidget({
    super.key,
    required this.original,
    required this.labels,
    required this.onSelect,
  });

  final bool original;
  final List<String> labels;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = BaseThemeWidget.of(context);
    final colors = theme.colors;
    final style = TextStyle(
      fontFamily: original
          ? 'UberMoveText-Medium'
          : theme.typography.familyFor(BaseTextRole.labelMedium),
      fontFamilyFallback: const ['Inter'],
      fontSize: original ? 14 : 13,
      fontWeight: FontWeight.w500,
      letterSpacing: original
          ? Theme.of(context).textTheme.labelLarge?.letterSpacing
          : 0.0,
    );
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    );
    final widths = <double>[];
    try {
      final measured = MediaQuery.boldTextOf(context)
          ? style.copyWith(fontWeight: FontWeight.bold)
          : style;
      for (final label in labels) {
        painter.text = TextSpan(text: label, style: measured);
        painter.layout();
        widths.add(painter.width.ceilToDouble());
      }
    } finally {
      painter.dispose();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final equal = widths.every(
          (width) => width + (original ? 24 : 6) <= available / labels.length,
        );
        if (original && equal) {
          return TrainingSegmentsWidget(
            labels: labels,
            index: 1,
            onSelect: onSelect,
          );
        }
        final minimum = [
          for (final width in widths)
            (width + 12)
                .clamp(original ? 48.0 : 52.0, double.infinity)
                .toDouble(),
        ];
        final spare = available - minimum.reduce((a, b) => a + b);
        final targets = [
          for (final (i, title) in labels.indexed)
            Semantics(
              button: true,
              selected: original ? i == 1 : null,
              inMutuallyExclusiveGroup: original,
              child: original
                  ? TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        animationDuration:
                            MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : BaseMotion.short.duration,
                        backgroundColor: i == 1
                            ? colors.contentPrimary
                            : colors.backgroundSecondary,
                        foregroundColor: i == 1
                            ? colors.contentInverse
                            : colors.contentPrimary,
                      ),
                      onPressed: () => onSelect(i),
                      child: Text(title, style: style),
                    )
                  : InkWell(
                      onTap: () => onSelect(i),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: [
                                Colors.green,
                                Colors.blue,
                                Colors.amber,
                              ][i],
                            ),
                            child: Icon(
                              [
                                Icons.chat_bubble_outline,
                                Icons.restaurant,
                                Icons.notes,
                              ][i],
                              color: i == 2 ? Colors.black : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          JourneyTextWidget(title, 13, 18, center: true),
                        ],
                      ),
                    ),
            ),
        ];
        if (!equal && spare < 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, target) in targets.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                target,
              ],
            ],
          );
        }
        final row = Row(
          children: [
            for (final (i, target) in targets.indexed)
              Expanded(
                flex: equal ? 1 : (minimum[i] + spare / labels.length).round(),
                child: target,
              ),
          ],
        );
        if (!original) return row;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(28),
          ),
          child: row,
        );
      },
    );
  }
}

final class RecipeHandleWidget extends StatelessWidget {
  const RecipeHandleWidget({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).maybePop(),
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: Align(
          alignment: const Alignment(0, -.64),
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: BaseThemeWidget.of(context).colors.borderOpaque,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    ),
  );
}
