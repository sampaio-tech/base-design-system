import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'kitchen_copy.dart';
import 'kitchen_artwork_widget.dart';

sealed class ServingPalette {
  const ServingPalette(
    this.action,
    this.onAction,
    this.surface,
    this.border,
    this.rule,
    this.primary,
    this.secondary,
    this.tint,
  );
  final Color action, onAction, surface, border, rule, primary, secondary, tint;
  static ServingPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const DarkServingPalette()
      : const LightServingPalette();
}

final class LightServingPalette extends ServingPalette {
  const LightServingPalette()
    : super(
        const Color(0xffc73e00),
        Colors.white,
        const Color(0xfff2f0ed),
        const Color(0xff777f7a),
        const Color(0xffdde4de),
        const Color(0xff111512),
        const Color(0xff545c58),
        const Color(0xfffff1e6),
      );
}

final class DarkServingPalette extends ServingPalette {
  const DarkServingPalette()
    : super(
        const Color(0xffff9545),
        const Color(0xff2b1103),
        const Color(0xff262321),
        const Color(0xffa1a6a4),
        const Color(0xff303633),
        Colors.white,
        const Color(0xffb8bfbc),
        const Color(0xff361c0c),
      );
}

final class ServingTextWidget extends StatelessWidget {
  const ServingTextWidget(
    this.value,
    this.size, {
    super.key,
    this.bold = false,
    this.muted = false,
    this.strike = false,
    this.onAction = false,
    this.center = false,
    this.height = 1.25,
    this.accent = false,
  });
  final String value;
  final double size;
  final bool bold, muted, strike, onAction, center, accent;
  final double height;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    return Text(
      value,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontFamily: BaseThemeWidget.of(context).typography.fontFamily,
        fontSize: size,
        height: height,
        letterSpacing: 0,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: accent
            ? palette.action
            : onAction
            ? palette.onAction
            : muted
            ? palette.secondary
            : palette.primary,
        decoration: strike ? TextDecoration.lineThrough : TextDecoration.none,
      ),
    );
  }
}

final class ServingHeaderWidget extends StatelessWidget {
  const ServingHeaderWidget({
    super.key,
    required this.back,
    required this.title,
    required this.action,
  });
  final VoidCallback back;
  final String title;
  final Widget action;
  @override
  Widget build(BuildContext context) {
    return BaseActionBarWidget(
      children: [
        IconButton(
          onPressed: back,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          padding: EdgeInsets.zero,
          icon: Transform.translate(
            offset: Offset(
              Directionality.of(context) == TextDirection.ltr ? -12 : 12,
              0,
            ),
            child: const BaseIconWidget(BaseIconData.back, size: 38),
          ),
        ),
        Expanded(child: ServingTextWidget(title, 20, bold: true, center: true)),
        action,
      ],
    );
  }
}

final class ServingFooterWidget extends StatelessWidget {
  const ServingFooterWidget({
    super.key,
    required this.open,
    required this.label,
    required this.artwork,
    this.focusNode,
  });
  final String label;
  final KitchenArtwork artwork;
  final VoidCallback? open;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: palette.rule),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: open,
          focusNode: focusNode,
          style: FilledButton.styleFrom(
            backgroundColor: palette.action,
            disabledBackgroundColor: palette.surface,
            foregroundColor: palette.onAction,
            minimumSize: const Size(0, 56),
            animationDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : BaseMotion.short.duration,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KitchenArtworkWidget(artwork),
              const SizedBox(width: 11),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'RecipeAction',
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    letterSpacing: 0,
                    height: 1.22,
                    color: open == null ? palette.secondary : palette.onAction,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class ServingCounterWidget extends StatelessWidget {
  const ServingCounterWidget({
    super.key,
    required this.count,
    required this.change,
  });
  final int count;
  final ValueChanged<int> change;
  @override
  Widget build(BuildContext context) {
    final copy = KitchenCopy.of(context);
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ServingTextWidget(copy.entries[22], 20, bold: true),
        const SizedBox(height: 5),
        ServingTextWidget(copy.originalYield, 14, muted: true),
      ],
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ServingAdjustmentWidget(
          increase: false,
          onPressed: count > 1 ? () => change(count - 1) : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 54),
          child: Semantics(
            liveRegion: true,
            excludeSemantics: true,
            label: copy.servings(count),
            child: ServingTextWidget('$count', 23, bold: true, center: true),
          ),
        ),
        ServingAdjustmentWidget(
          increase: true,
          onPressed: count < 24 ? () => change(count + 1) : null,
        ),
      ],
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [label, controls],
    );
  }
}

final class ServingAdjustmentWidget extends StatelessWidget {
  const ServingAdjustmentWidget({
    super.key,
    required this.increase,
    required this.onPressed,
  });
  final bool increase;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    final copy = KitchenCopy.of(context);
    return Tooltip(
      message: increase ? '+' : '−',
      excludeFromSemantics: true,
      child: Semantics(
        label: increase ? copy.increaseServings : copy.decreaseServings,
        child: IconButton.filled(
          onPressed: onPressed,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(48),
            backgroundColor: increase ? palette.action : palette.surface,
            disabledBackgroundColor: palette.surface,
            padding: EdgeInsets.zero,
          ),
          icon: BaseIconWidget(
            increase ? BaseIconData.plus : BaseIconData.minus,
            size: increase ? 32 : 28,
            color: onPressed == null
                ? palette.border
                : increase
                ? palette.onAction
                : palette.primary,
          ),
        ),
      ),
    );
  }
}

final class ServingIngredientWidget extends StatelessWidget {
  const ServingIngredientWidget({
    super.key,
    required this.name,
    required this.amount,
    required this.checked,
    required this.index,
    required this.pasta,
    required this.dense,
  });
  final String name, amount;
  final bool checked, pasta, dense;
  final int index;
  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : BaseMotion.short.duration;
    final quantity = ServingTextWidget(amount, 15, bold: true, muted: checked);
    final label = ServingTextWidget(name, 16, muted: checked, strike: checked);
    final stacked =
        !pasta ||
        MediaQuery.textScalerOf(context).scale(16) > 17 ||
        MediaQuery.sizeOf(context).width < 380;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: dense ? 52 : 56),
      child: Row(
        children: [
          AnimatedContainer(
            duration: duration,
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: checked ? palette.action : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: checked ? palette.action : palette.border,
                width: 1.5,
              ),
            ),
            child: OverflowBox(
              maxHeight: 29,
              maxWidth: 29,
              child: AnimatedOpacity(
                opacity: checked ? 1 : 0,
                duration: duration,
                child: BaseIconWidget(
                  BaseIconData.check,
                  size: 29,
                  color: palette.onAction,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (pasta) ...[
            IngredientSpotWidget(index),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Container(
              constraints: BoxConstraints(minHeight: dense ? 52 : 56),
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                border: index == 5
                    ? null
                    : Border(
                        bottom: BorderSide(width: .7, color: palette.rule),
                      ),
              ),
              child: stacked
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [label, quantity],
                    )
                  : Row(
                      children: [
                        Expanded(child: label),
                        const SizedBox(width: 8),
                        quantity,
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

final class IngredientSpotWidget extends StatelessWidget {
  const IngredientSpotWidget(this.index, {super.key});
  final int index;
  static const _illustrations = [
    '<g transform="rotate(-24 24 24)"><path fill="#F6B232" d="M4 7L22 18H26L44 7L41 15L45 20L42 25L45 30L41 35L44 41L26 30H22L4 41L7 34L3 29L6 24L3 19L7 14Z"/><path fill="#CB680B" d="M7 17L23 22V26L7 31L15 24ZM41 17L25 22V26L41 31L33 24Z"/><rect x="20" y="16" width="8" height="16" rx="4" fill="#FFDC70"/></g>',
    '<circle cx="31" cy="20" r="14" fill="#C52D14"/><circle cx="18" cy="28" r="15" fill="#FF5535"/><path fill="#07814C" d="M18 16L24 9L23 16L31 18L22 20L20 26L16 20L8 19L14 16L12 11ZM29 9L25 1L33 7L41 5L37 11L42 14L32 13L27 17Z"/><ellipse cx="11" cy="27" rx="3" ry="4" fill="#FFA88F"/>',
    '<rect x="8" y="11" width="32" height="33" rx="8" fill="#59812A"/><rect x="10" y="5" width="28" height="8" rx="2" fill="#E8AA42"/><path fill="#94BC3F" d="M8 18H40V33H8Z"/><circle cx="24" cy="26" r="10" fill="#FFF4CC"/><path fill="#226C32" d="M20 32Q13 21 31 20Q31 34 20 32"/>',
    '<path fill="#E69022" d="M3 25L33 6Q45 11 45 24V38L3 41Z"/><path fill="#FFE181" d="M3 25L33 6Q43 12 44 19Z"/><path fill="#FFBE39" d="M3 25L39 20V37L3 41Z"/><path stroke="#D97711" stroke-width="3" d="M14 30L29 28M22 34L32 33"/><path stroke="#F8B337" stroke-width="2" d="M21 19L32 13"/>',
    '<path fill="#138454" d="M22 37Q-1 35 4 11Q27 12 22 37Z"/><path fill="#68B543" d="M23 29Q19 5 44 4Q45 29 23 29Z"/><path fill="#299B52" d="M22 39Q32 26 46 30Q37 47 22 39Z"/><path stroke="#B6DB63" fill="none" stroke-width="2.5" d="M19 45L26 25L37 13M21 37L10 20"/>',
    '<g transform="rotate(22 24 24)"><path fill="#8298AF" d="M14 15Q13 2 24 2Q35 2 34 15Z"/><path fill="#BAD9ED" d="M14 16H34L39 40L36 44H12L9 40Z"/><path fill="#F6FDFF" d="M15 28L31 23L34 39H13Z"/><circle cx="21" cy="7" r="1.6" fill="#344250"/><circle cx="27" cy="9" r="1.6" fill="#344250"/></g>',
  ];
  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">${_illustrations[index]}</svg>',
    width: 34,
    height: 34,
    excludeFromSemantics: true,
  );
}

final class RecipeEditWidget extends StatefulWidget {
  const RecipeEditWidget({super.key, required this.edit});
  final VoidCallback edit;
  @override
  State<RecipeEditWidget> createState() => _RecipeEditWidgetState();
}

final class _RecipeEditWidgetState extends State<RecipeEditWidget> {
  final states = WidgetStatesController();
  @override
  void dispose() {
    states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ServingPalette.of(context);
    return IconButton(
      statesController: states,
      tooltip: KitchenCopy.of(context).edit,
      onPressed: widget.edit,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: ValueListenableBuilder<Set<WidgetState>>(
        valueListenable: states,
        builder: (context, value, child) {
          final pressed = value.contains(WidgetState.pressed);
          final duration = MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : BaseMotion.short.duration;
          return AnimatedContainer(
            duration: duration,
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pressed ? palette.tint : palette.surface,
            ),
            alignment: Alignment.center,
            child: AnimatedScale(
              scale: pressed ? .95 : 1,
              duration: duration,
              child: KitchenArtworkWidget(
                RecipeArtwork.pencil,
                size: 23,
                tint: pressed ? palette.action : palette.primary,
              ),
            ),
          );
        },
      ),
    );
  }
}

final class RecipeFavoriteWidget extends StatelessWidget {
  const RecipeFavoriteWidget({
    super.key,
    required this.selected,
    required this.toggle,
  });
  final bool selected;
  final VoidCallback toggle;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: selected,
      excludeSemantics: true,
      button: true,
      enabled: true,
      onTap: toggle,
      label: KitchenCopy.of(context).books.last,
      child: IconButton(
        onPressed: toggle,
        tooltip: KitchenCopy.of(context).books.last,
        icon: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : BaseMotion.short.duration,
          child: selected
              ? const KitchenArtworkWidget(RecipeArtwork.favorite, size: 26)
              : const BaseIconWidget(BaseIconData.heart, size: 26),
        ),
      ),
    );
  }
}
