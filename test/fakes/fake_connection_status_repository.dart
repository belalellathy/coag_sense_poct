import 'dart:async';

import 'package:coag_sense_poct/features/monitoring/repositories/connection_status_repository.dart';

/// In-memory connection stream for tests.
class FakeConnectionStatusRepository implements ConnectionStatusRepository {
  FakeConnectionStatusRepository({this._connected = true});

  final StreamController<bool> _controller = StreamController<bool>.broadcast(
    sync: true,
  );
  bool _connected;
  int activeListeners = 0;

  bool get connected => _connected;

  @override
  Stream<bool> watchConnected() {
    late final StreamController<bool> local;
    StreamSubscription<bool>? subscription;
    local = StreamController<bool>(
      onListen: () {
        activeListeners++;
        local.add(_connected);
        subscription = _controller.stream.listen(local.add);
      },
      onCancel: () {
        activeListeners--;
        subscription?.cancel();
        subscription = null;
      },
    );
    return local.stream;
  }

  void setConnected(bool connected) {
    _connected = connected;
    _controller.add(connected);
  }

  Future<void> close() => _controller.close();
}
