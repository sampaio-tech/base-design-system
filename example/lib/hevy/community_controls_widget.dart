import 'package:base_design_system/base_design_system.dart';
import 'package:flutter/material.dart';
import 'member_activity.dart';
import 'member_copy.dart';

@immutable
sealed class CommunityPalette {
  const CommunityPalette();
  static CommunityPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const CommunityNight()
      : const CommunityDay();

  Color get accent;
  Color get onAccent;
  Color get tint;
  Color get surface;
  Color get muted;
  Color get rule;
  Color get liked;
}

final class CommunityDay extends CommunityPalette {
  const CommunityDay();
  @override
  Color get accent => const Color(0xff6125c6);
  @override
  Color get onAccent => Colors.white;
  @override
  Color get tint => const Color(0xfff0e9ff);
  @override
  Color get surface => const Color(0xfff3f2f6);
  @override
  Color get muted => const Color(0xff595568);
  @override
  Color get rule => const Color(0xffe4e1eb);
  @override
  Color get liked => const Color(0xffcf194b);
}

final class CommunityNight extends CommunityPalette {
  const CommunityNight();
  @override
  Color get accent => const Color(0xffc1a6ff);
  @override
  Color get onAccent => const Color(0xff1b093c);
  @override
  Color get tint => const Color(0xff302449);
  @override
  Color get surface => const Color(0xff211f29);
  @override
  Color get muted => const Color(0xffbdbacb);
  @override
  Color get rule => const Color(0xff34313e);
  @override
  Color get liked => const Color(0xffff708e);
}

Duration communityMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 140);

final class CommunityAvatarWidget extends StatelessWidget {
  const CommunityAvatarWidget(this.member, {super.key, this.radius = 23});
  final CommunityMember member;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (member) {
      CommunityAuthor() => (const Color(0xffddd3ff), const Color(0xff4927a9)),
      CommunityRunner() => (const Color(0xffc1f2ed), const Color(0xff005550)),
      CommunityViewer() => (const Color(0xffffdeb0), const Color(0xff773a00)),
    };
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: background,
        child: Text(
          member.initials,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: 'RecipeAction',
            fontSize: radius * .7,
            fontWeight: FontWeight.w800,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

final class CommunityPersonWidget extends StatelessWidget {
  const CommunityPersonWidget({
    super.key,
    required this.member,
    required this.detail,
    required this.onPressed,
    this.following,
  });
  final CommunityMember member;
  final String detail;
  final VoidCallback onPressed;
  final bool? following;

  @override
  Widget build(BuildContext context) {
    final palette = CommunityPalette.of(context);
    final copy = MemberCopy.of(context);
    final selected = following == true;
    final narrow =
        MediaQuery.sizeOf(context).width /
            MediaQuery.textScalerOf(context).scale(1) <
        326;
    final identity = Row(
      children: [
        CommunityAvatarWidget(member),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: TextStyle(fontSize: 14, color: palette.muted),
              ),
            ],
          ),
        ),
        if (following == null) const BaseIconWidget(BaseIconData.chevronRight),
      ],
    );
    return Semantics(
      button: true,
      selected: following,
      hint: following == null
          ? null
          : selected
          ? copy.unfollow
          : copy.follow,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: following == null
              ? identity
              : Flex(
                  direction: narrow ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: narrow
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    if (narrow) identity else Expanded(child: identity),
                    const SizedBox(width: 6, height: 6),
                    AnimatedContainer(
                      constraints: const BoxConstraints(minHeight: 48),
                      duration: communityMotion(context),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: selected ? palette.accent : palette.tint,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: AnimatedSwitcher(
                        duration: communityMotion(context),
                        child: Row(
                          key: ValueKey(selected),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BaseIconWidget(
                              selected ? BaseIconData.check : BaseIconData.plus,
                              size: 21,
                              color: selected
                                  ? palette.onAccent
                                  : palette.accent,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              selected ? copy.following : copy.follow,
                              style: TextStyle(
                                color: selected
                                    ? palette.onAccent
                                    : palette.accent,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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

@immutable
sealed class CommunitySymbol {
  const CommunitySymbol();
}

final class MemberGroup extends CommunitySymbol {
  const MemberGroup();
}

final class SendComment extends CommunitySymbol {
  const SendComment();
}

final class SelectedHome extends CommunitySymbol {
  const SelectedHome();
}

final class LikedWorkout extends CommunitySymbol {
  const LikedWorkout();
}

final class CommunitySymbolPainter extends CustomPainter {
  const CommunitySymbolPainter(this.symbol, this.color);
  final CommunitySymbol symbol;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32, size.height / 32);
    final brush = Paint()..color = color;
    switch (symbol) {
      case MemberGroup():
        const purple = Color(0xff3c148a);
        canvas.drawCircle(const Offset(16, 16), 16, brush..color = purple);
        for (final x in [8.0, 24.0, 16.0]) {
          final center = x == 16;
          final fill = center ? Colors.white : const Color(0xffffce66);
          final head = Offset(x, center ? 10 : 13);
          final body = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, center ? 21 : 20),
              width: center ? 12 : 9,
              height: center ? 10 : 7,
            ),
            const Radius.circular(3),
          );
          if (center) {
            canvas.drawCircle(head, 5.5, brush..color = purple);
            canvas.drawRRect(body.inflate(1), brush);
          }
          canvas.drawCircle(head, center ? 4.5 : 3.4, brush..color = fill);
          canvas.drawRRect(body, brush);
        }
      case SendComment():
        canvas.drawPath(
          Path()
            ..moveTo(2, 12)
            ..lineTo(30, 3)
            ..lineTo(21, 30)
            ..lineTo(14, 20)
            ..close(),
          brush,
        );
        canvas.drawPath(
          Path()
            ..moveTo(14, 20)
            ..lineTo(30, 3)
            ..lineTo(18, 22)
            ..close(),
          brush..color = const Color(0xff9d81ed),
        );
      case SelectedHome():
        canvas.drawPath(
          Path()
            ..moveTo(2, 14)
            ..lineTo(16, 2)
            ..lineTo(30, 14)
            ..lineTo(30, 30)
            ..lineTo(20, 30)
            ..lineTo(20, 19)
            ..lineTo(12, 19)
            ..lineTo(12, 30)
            ..lineTo(2, 30)
            ..close(),
          brush,
        );
      case LikedWorkout():
        canvas.drawPath(
          Path()
            ..moveTo(16, 28)
            ..lineTo(4, 16)
            ..cubicTo(-3, 6, 9, -1, 16, 7)
            ..cubicTo(23, -1, 35, 6, 28, 16)
            ..close(),
          brush,
        );
    }
  }

  @override
  bool shouldRepaint(CommunitySymbolPainter oldDelegate) =>
      oldDelegate.symbol != symbol || oldDelegate.color != color;
}

final class CommunityActionWidget extends StatelessWidget {
  const CommunityActionWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.symbol,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final CommunitySymbol? symbol;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = CommunityPalette.of(context);
    final painter = symbol;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        disabledBackgroundColor: palette.surface,
        disabledForegroundColor: palette.muted,
        minimumSize: compact ? const Size.square(48) : const Size(0, 56),
        padding: EdgeInsets.all(compact ? 8 : 10),
        animationDuration: communityMotion(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (painter != null)
            Semantics(
              label: compact ? label : null,
              child: CustomPaint(
                size: Size.square(compact ? 26 : 32),
                painter: CommunitySymbolPainter(
                  painter,
                  onPressed == null ? palette.muted : palette.onAccent,
                ),
              ),
            ),
          if (!compact) ...[
            if (painter != null) const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'RecipeAction',
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  height: 1.22,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class CommunityConfirmationWidget extends StatelessWidget {
  const CommunityConfirmationWidget({
    super.key,
    required this.title,
    required this.action,
  });
  final String title, action;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(MemberCopy.of(context).localOnly),
      const SizedBox(height: 20),
      CommunityActionWidget(
        label: action,
        onPressed: () {
          if (ModalRoute.of(context)?.isCurrent == true) {
            Navigator.pop(context, true);
          }
        },
      ),
      TextButton(
        onPressed: () {
          if (ModalRoute.of(context)?.isCurrent == true) {
            Navigator.pop(context, false);
          }
        },
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
    ],
  );
}

final class CommunityDockWidget extends StatelessWidget {
  const CommunityDockWidget({super.key, required this.onSelect});
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = CommunityPalette.of(context);
    final labels = MemberCopy.of(context).tabs;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.rule)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 32),
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              for (final (index, icon) in const [
                BaseIconData.home,
                BaseIconData.fitness,
                BaseIconData.person,
              ].indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: index == 0,
                    child: InkWell(
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (index == 0)
                              CustomPaint(
                                size: const Size.square(24),
                                painter: CommunitySymbolPainter(
                                  const SelectedHome(),
                                  palette.accent,
                                ),
                              )
                            else
                              BaseIconWidget(icon, color: palette.muted),
                            const SizedBox(height: 4),
                            Text(
                              labels[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: index == 0
                                    ? palette.accent
                                    : palette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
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
