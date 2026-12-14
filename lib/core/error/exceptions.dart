/// Thrown when Firebase is unusable because the app configuration is incomplete.
class FirebaseConfigException implements Exception {
  const FirebaseConfigException(this.message);

  final String message;

  @override
  String toString() => 'FirebaseConfigException: $message';
}
