import 'connection_status_repository.dart';

/// Simulated connection state used only in debug builds with the mock flag.
class MockConnectionStatusRepository implements ConnectionStatusRepository {
  const MockConnectionStatusRepository();

  @override
  Stream<bool> watchConnected() => Stream<bool>.value(true);
}
