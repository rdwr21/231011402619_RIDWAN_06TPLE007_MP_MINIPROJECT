import 'package:equatable/equatable.dart';

import '../../models/user_model.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  final LoginStatus status;
  final UserModel? user;
  final String? errorMessage;
  final List<UserModel> participants;

  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.errorMessage,
    this.participants = const [],
  });

  LoginState copyWith({
    LoginStatus? status,
    UserModel? user,
    String? errorMessage,
    List<UserModel>? participants,
  }) {
    return LoginState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      participants: participants ?? this.participants,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage, participants];
}
