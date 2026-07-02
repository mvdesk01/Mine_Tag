import '../../domain/entities/user_entity.dart';

abstract class LoginState {
  const LoginState();
}

// represent initial or default state when the screen is just opened
class LoginInitial extends LoginState {
  const LoginInitial();
}

class LoginLoading extends LoginState {
  const LoginLoading();
}

class LoginSuccess extends LoginState {
  final UserEntity user;

  const LoginSuccess(this.user);
}

class LoginFailure extends LoginState {
  final String message;

  const LoginFailure(this.message);
}