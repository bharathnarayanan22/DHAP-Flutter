import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String message;
  final User user;
  const AuthSuccess({required this.message, required this.user});

  @override
  List<Object> get props => [message, user];
}

class AuthFailure extends AuthState {
  final String error;
  const AuthFailure({required this.error});
}

class AuthModeState extends AuthState {
  final bool isLogin;
  const AuthModeState({required this.isLogin});
  @override
  List<Object> get props => [isLogin];
}

// class LogoutSuccess extends AuthState {
//   final String message;
//   LogoutSuccess({required this.message});
// }

