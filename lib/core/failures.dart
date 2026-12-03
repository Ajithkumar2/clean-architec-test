import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable{
  @override
  List<Object> get props => [];
}

class ServerFailure extends Failure {}

class NetworkFailure extends Failure {}

class UnknownFailure extends Failure {}

class CancelledByUserFailure extends Failure {}

class AuthFailure extends Failure {
  final String message;

  AuthFailure(this.message);

  @override
  List<Object> get props => [message];
}