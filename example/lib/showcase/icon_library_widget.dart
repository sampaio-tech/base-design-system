import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';

final class IconLibraryWidget extends StatelessWidget {
  const IconLibraryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BaseNavigationHeaderWidget(
                      title: 'Icon library',
                      leading: BaseButtonWidget.assetIcon(
                        icon: BaseIconData.back,
                        semanticLabel: 'Back',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const BaseTextWidget(
                      '24-point vector glyphs with semantic color.',
                      tone: BaseTextTone.secondary,
                    ),
                    const SizedBox(height: 16),
                    const BaseSectionHeaderWidget(title: 'Public Base Web'),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 128,
                  mainAxisExtent: 108,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      IconTileWidget(icon: BaseIconData.publicValues[index]),
                  childCount: BaseIconData.publicValues.length,
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              sliver: SliverToBoxAdapter(
                child: BaseSectionHeaderWidget(title: 'Original system icons'),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 128,
                  mainAxisExtent: 108,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      IconTileWidget(icon: BaseIconData.originalValues[index]),
                  childCount: BaseIconData.originalValues.length,
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              sliver: SliverToBoxAdapter(
                child: BaseSectionHeaderWidget(title: 'Illustrations'),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 112,
                  mainAxisExtent: 108,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => IllustrationTileWidget(
                    illustration: BaseIllustrationData.values[index],
                  ),
                  childCount: BaseIllustrationData.values.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class IconTileWidget extends StatelessWidget {
  const IconTileWidget({super.key, required this.icon});
  final BaseIconData icon;

  @override
  Widget build(BuildContext context) => BaseCardWidget(
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BaseIconWidget(icon),
        const SizedBox(height: 8),
        Flexible(
          child: BaseTextWidget(
            icon.path
                .split('/')
                .last
                .replaceAll('.svg', '')
                .replaceAll('-', ' '),
            role: BaseTextRole.caption,
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
        ),
      ],
    ),
  );
}

final class IllustrationTileWidget extends StatelessWidget {
  const IllustrationTileWidget({super.key, required this.illustration});
  final BaseIllustrationData illustration;

  @override
  Widget build(BuildContext context) => BaseCardWidget(
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BaseIllustrationWidget(illustration, size: 48),
        const SizedBox(height: 6),
        Flexible(
          child: BaseTextWidget(
            illustration.path
                .split('/')
                .last
                .replaceAll('.svg', '')
                .replaceAll('-', ' '),
            role: BaseTextRole.caption,
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
        ),
      ],
    ),
  );
}
