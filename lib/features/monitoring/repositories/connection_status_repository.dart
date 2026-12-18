/// Reports whether the app is connected to the readings backend.
abstract interface class ConnectionStatusRepository {
  Stream<bool> watchConnected();
}
