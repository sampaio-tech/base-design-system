import 'package:flutter/material.dart';
import 'package:base_design_system/base_design_system.dart';
import '../journey/journey_widget.dart';
import '../journey/profile_widget.dart';
import '../hevy/member_parts_widget.dart';
import '../gym/training_media_widget.dart';
import 'kitchen_data.dart';
import 'kitchen_copy.dart';
import 'kitchen_parts_widget.dart';

final class RecipeSheetWidget extends StatelessWidget {
  const RecipeSheetWidget({
    super.key,
    required this.post,
    required this.original,
    required this.photos,
    required this.back,
    required this.open,
    required this.option,
    required this.explain,
    required this.style,
  });
  final bool post, original;
  final KitchenPhotos? photos;
  final VoidCallback back, open;
  final ValueChanged<int> option;
  final ValueChanged<String> explain;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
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
                        const SizedBox(height: 34),
                        DishPhotoWidget(
                          const Pasta(),
                          photos,
                          height: original ? 293 : 240,
                          label: '20 min',
                        ),
                        const SizedBox(height: 18),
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
          Positioned.fill(
            child: ModalBarrier(
              color: Colors.black.withValues(alpha: .46),
              onDismiss: back,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: colors.backgroundPrimary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  MediaQuery.paddingOf(
                    context,
                  ).bottom.clamp(38, double.infinity),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.borderOpaque,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    KitchenHeadingWidget(post ? c.send : c.add),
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
                      if (original)
                        TrainingSegmentsWidget(
                          labels: c.apps,
                          index: 1,
                          onSelect: (i) => i == 1 ? open() : explain(c.apps[i]),
                        )
                      else
                        Row(
                          children: [
                            for (final (i, title) in c.apps.indexed)
                              Expanded(
                                child: InkWell(
                                  onTap: () => i == 1 ? open() : explain(title),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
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
                                          color: i == 2
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      JourneyTextWidget(
                                        title,
                                        13,
                                        18,
                                        center: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      SizedBox(height: original ? 14 : 21),
                      MemberActionWidget(c.open, style: style, onPressed: open),
                    ] else
                      for (final (i, label) in c.options.indexed)
                        InkWell(
                          onTap: () => option(i),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 66),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: colors.borderOpaque,
                                  width: .6,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  [
                                    Icons.send_outlined,
                                    Icons.camera_alt_outlined,
                                    Icons.bookmark_border,
                                    Icons.notes,
                                    Icons.edit_outlined,
                                  ][i],
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: JourneyTextWidget(label, 16, 22),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
