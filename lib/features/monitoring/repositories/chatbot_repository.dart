import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';

/// Extension hook for a future chat experience.
///
/// Contract only in this phase. It has no implementation and is not registered.
abstract interface class ChatbotRepository {
  Future<Either<Failure, String>> sendMessage(String message);
}
