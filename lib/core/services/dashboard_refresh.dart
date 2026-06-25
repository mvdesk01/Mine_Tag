import 'dart:async';

class DashboardRefreshNotifier {

  static final StreamController<bool>
  _controller =
  StreamController<bool>.broadcast();

  static Stream<bool> get stream =>
      _controller.stream;

  static void refresh() {

    _controller.add(true);
  }
}