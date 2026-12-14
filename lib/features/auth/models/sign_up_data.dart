import 'package:equatable/equatable.dart';

/// Form payload for sign-up.
///
/// It exists only so the controller can validate and submit the form in one
/// call. The password is passed to the repository and never stored in any
/// controller state or emitted to the UI.
class SignUpData extends Equatable {
  const SignUpData({
    required this.fullName,
    required this.email,
    required this.password,
    required this.age,
    required this.gender,
    required this.lastLabPt,
    required this.lastLabInr,
    required this.takingAnticoagulants,
  });

  final String fullName;
  final String email;
  final String password;
  final String age;
  final String gender;
  final String lastLabPt;
  final String lastLabInr;
  final bool takingAnticoagulants;

  @override
  List<Object?> get props => [
    fullName,
    email,
    password,
    age,
    gender,
    lastLabPt,
    lastLabInr,
    takingAnticoagulants,
  ];
}
