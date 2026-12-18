import 'package:firebase_database/firebase_database.dart';

import '../../../core/constants/firebase_paths.dart';
import 'connection_status_repository.dart';

/// Watches the Realtime Database `.info/connected` flag.
class FirebaseConnectionStatusRepository implements ConnectionStatusRepository {
  FirebaseConnectionStatusRepository(this._database);

  final FirebaseDatabase _database;

  @override
  Stream<bool> watchConnected() {
    return _database
        .ref(FirebasePaths.connectedInfo)
        .onValue
        .map((event) => event.snapshot.value == true)
        .distinct();
  }
}
