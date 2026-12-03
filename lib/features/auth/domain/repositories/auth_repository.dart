import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AppUser>> signInWithGoogle();
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, AppUser?>> getCurrentUser();
  Stream<AppUser?> get authStateChanges;
}
