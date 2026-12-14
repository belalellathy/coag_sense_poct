import 'package:equatable/equatable.dart';

/// The signed-in user as the app needs it.
///
/// Controllers and views never see Firebase types such as `User`.
class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.email});

  final String uid;
  final String email;

  @override
  List<Object?> get props => [uid, email];
}
