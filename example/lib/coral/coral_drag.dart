part of 'coral_flow_widget.dart';

final class _CoralDrag {
  _CoralDrag(scheduler.TickerProvider provider, this.anchors) {
    ticker = provider.createTicker(scroll);
  }

  final List<GlobalKey> anchors;
  final controller = ScrollController();
  final destination = ValueNotifier<Meal?>(null);
  late final scheduler.Ticker ticker;
  Entry? source;
  int? pointer;
  bool active = false;
  Offset? location;
  Duration previous = Duration.zero;

  void down(Entry entry, gestures.PointerDownEvent event) {
    if (pointer != null) return;
    pointer = event.pointer;
    source = entry;
  }

  void start(Entry entry) {
    if (identical(source, entry)) active = true;
  }

  Rect? get viewport {
    if (!controller.hasClients) return null;
    final position = controller.position;
    final box = position.context.notificationContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !position.hasViewportDimension) {
      return null;
    }
    return box.localToGlobal(Offset.zero) &
        Size(box.size.width, position.viewportDimension);
  }

  Meal? target(Offset point) {
    if (viewport?.contains(point) != true) return null;
    for (final (index, key) in anchors.indexed) {
      final meal = CoralSession.meals[index];
      if (meal == source?.meal) continue;
      final box = key.currentContext?.findRenderObject();
      if (box is RenderBox &&
          box.hasSize &&
          box.size.contains(box.globalToLocal(point))) {
        return meal;
      }
    }
    return null;
  }

  double get velocity {
    final bounds = viewport;
    final point = location;
    if (bounds == null || point == null || !bounds.contains(point)) return 0;
    final band = (bounds.height * .14).clamp(1.0, 72.0);
    final top = (band - (point.dy - bounds.top)).clamp(0.0, band);
    final bottom = (band - (bounds.bottom - point.dy)).clamp(0.0, band);
    return 280 * (bottom - top) / band;
  }

  void move(gestures.PointerMoveEvent event) {
    if (!active || pointer != event.pointer) return;
    location = event.position;
    destination.value = target(event.position);
    if (velocity == 0) {
      ticker.stop();
    } else if (!ticker.isActive) {
      previous = Duration.zero;
      ticker.start();
    }
  }

  void scroll(Duration elapsed) {
    final speed = velocity;
    if (speed == 0) {
      ticker.stop();
      return;
    }
    final seconds =
        (elapsed - previous).inMicroseconds.clamp(0, 50000) / 1000000;
    previous = elapsed;
    if (seconds == 0) return;
    final position = controller.position;
    final next = (position.pixels + seconds * speed)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if (next == position.pixels) {
      ticker.stop();
      return;
    }
    position.jumpTo(next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (active && location != null) destination.value = target(location!);
    });
  }

  void release(
    gestures.PointerUpEvent event,
    void Function(Entry, Meal) moveEntry,
  ) {
    if (pointer != event.pointer) return;
    final entry = source;
    final meal = active && location != null ? target(event.position) : null;
    stop();
    if (entry != null && meal != null) moveEntry(entry, meal);
  }

  void cancel(gestures.PointerCancelEvent event) {
    if (pointer == event.pointer) stop();
  }

  void stop() {
    ticker.stop();
    pointer = null;
    source = null;
    active = false;
    location = null;
    destination.value = null;
  }

  void dispose() {
    pointer = null;
    active = false;
    ticker.dispose();
    controller.dispose();
    destination.dispose();
  }
}
