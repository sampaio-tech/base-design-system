import 'package:flutter/cupertino.dart';

final class BaseFlowWidget<T extends Object> extends StatefulWidget {
  const BaseFlowWidget({
    super.key,
    required this.steps,
    required this.onBack,
    required this.builder,
    this.delegateFirstBack = false,
  });
  static Future<R?> push<R>(BuildContext context, {required Widget child}) {
    FocusScope.of(context).unfocus();
    return Navigator.of(context).push<R>(
      MediaQuery.disableAnimationsOf(context)
          ? PageRouteBuilder<R>(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (context, primary, secondary) => child,
            )
          : CupertinoPageRoute<R>(builder: (context) => child),
    );
  }

  final List<T> steps;
  final VoidCallback onBack;
  final Widget Function(BuildContext, T) builder;
  final bool delegateFirstBack;
  @override
  State<BaseFlowWidget<T>> createState() => _BaseFlowWidgetState<T>();
}

final class _BaseFlowWidgetState<T extends Object>
    extends State<BaseFlowWidget<T>> {
  final navigator = GlobalKey<NavigatorState>();
  Future<void> back(bool popped, Object? result) async {
    if (popped) return;
    final handled = await navigator.currentState!.maybePop();
    if (mounted && !handled) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    assert(steps.isNotEmpty);
    final builder = widget.builder;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return PopScope<Object?>(
      canPop: widget.delegateFirstBack && steps.length == 1,
      onPopInvokedWithResult: back,
      child: Navigator(
        key: navigator,

        onDidRemovePage: (removed) {
          if (steps.length > 1 &&
              reduced == (removed is _InstantPage) &&
              removed.key == ValueKey((steps.length - 1, steps.last))) {
            widget.onBack();
          }
        },
        pages: [
          for (final (index, step) in steps.indexed)
            if (reduced)
              _InstantPage(
                key: ValueKey((index, step)),
                child: Builder(builder: (context) => builder(context, step)),
              )
            else
              CupertinoPage<void>(
                key: ValueKey((index, step)),
                child: Builder(builder: (context) => builder(context, step)),
              ),
        ],
      ),
    );
  }
}

final class _InstantPage extends Page<void> {
  const _InstantPage({required super.key, required this.child});
  final Widget child;
  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, animation, secondaryAnimation) =>
        (ModalRoute.of(context)!.settings as _InstantPage).child,
  );
}
