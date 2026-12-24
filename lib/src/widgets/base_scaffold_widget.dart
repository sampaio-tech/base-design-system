import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/exports.dart';

final class BaseScaffoldWidget extends StatelessWidget {
  const BaseScaffoldWidget({
    super.key,
    required this.content,
    this.header,
    this.footer,
    this.bottomNavigationBar,
    this.minimum = EdgeInsets.zero,
    this.controller,
  });
  final Widget content;
  final Widget? header, footer, bottomNavigationBar;
  final EdgeInsets minimum;
  final ScrollController? controller;
  @override
  Widget build(BuildContext context) {
    final background = BaseThemeWidget.of(context).colors.backgroundPrimary;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: background,
        bottomNavigationBar: bottomNavigationBar,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          minimum: minimum,
          child: LayoutBuilder(
            builder: (context, space) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: space.maxHeight * .3,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      physics: const ClampingScrollPhysics(),
                      child: header,
                    ),
                  ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: SingleChildScrollView(
                      controller: controller,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: content,
                    ),
                  ),
                ),
                if (footer != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: space.maxHeight * .55,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      physics: const ClampingScrollPhysics(),
                      child: footer,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
