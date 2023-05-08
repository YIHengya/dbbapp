import 'dart:async';

class EventBus {
  final StreamController _streamController = StreamController.broadcast();

  StreamSubscription<T> on<T>(void Function(T) onData) {
    return _streamController.stream.where((event) => event is T).cast<T>().listen(onData);
  }

  void fire(event) {
    _streamController.add(event);
  }

  void dispose() {
    _streamController.close();
  }
}

final eventBus = EventBus();
