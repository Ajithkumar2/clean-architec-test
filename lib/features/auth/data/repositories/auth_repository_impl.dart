import 'dart:io';

import 'package:cchelper/core/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() async {
    try {
      final userModel = await remoteDataSource.signInWithGoogle();
      return Right(userModel.toEntity());
    } on GoogleSignInException catch (e) {
      return Left(_mapGoogleSignInException(e));
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    } on SocketException {
      return Left(NetworkFailure());
    } catch (_) {
      return Left(AuthFailure('An unexpected error occurred during sign-in. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remoteDataSource.signOut();
      return const Right(null);
    } on SocketException {
      return Left(NetworkFailure());
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    } catch (_) {
      return Left(AuthFailure('Failed to sign out. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AppUser?>> getCurrentUser() async {
    try {
      final userModel = await remoteDataSource.getCurrentUser();
      return Right(userModel?.toEntity());
    } catch (_) {
      return Left(AuthFailure('Failed to check current authentication state.'));
    }
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return remoteDataSource.authStateChanges.map((userModel) => userModel?.toEntity());
  }

  Failure _mapGoogleSignInException(GoogleSignInException e) {
    final desc = e.description?.toLowerCase() ?? '';
    if (desc.contains('network') || desc.contains('internet')) {
      return NetworkFailure();
    }

    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
      case GoogleSignInExceptionCode.interrupted:
        // Android Credential Manager can report platform failures (e.g. "[16] Account reauth failed.")
        // under the canceled code; surface those as AuthFailure instead of silently ignoring them.
        if (desc.contains('failed') || desc.contains('error') || desc.contains('reauth')) {
          return AuthFailure(e.description ?? 'Google sign-in failed. Please try again.');
        }
        return CancelledByUserFailure();
      case GoogleSignInExceptionCode.clientConfigurationError:
        return AuthFailure('Google Sign-In is not configured properly for this app.');
      case GoogleSignInExceptionCode.providerConfigurationError:
        return AuthFailure('Google Sign-In provider is currently unavailable.');
      case GoogleSignInExceptionCode.uiUnavailable:
        return AuthFailure('Unable to display the Google Sign-In screen.');
      case GoogleSignInExceptionCode.unknownError:
      case GoogleSignInExceptionCode.userMismatch:
        return AuthFailure(e.description ?? 'Google sign-in failed. Please try again.');
    }
  }

  Failure _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return NetworkFailure();
      case 'account-exists-with-different-credential':
        return AuthFailure('An account already exists with a different sign-in method.');
      case 'user-disabled':
        return AuthFailure('This account has been disabled. Please contact support.');
      case 'invalid-credential':
        return AuthFailure('Your Google sign-in credentials are invalid or expired.');
      case 'operation-not-allowed':
        return AuthFailure('Google sign-in is not enabled for this project.');
      default:
        return AuthFailure(e.message ?? 'Authentication failed. Please try again.');
    }
  }
}
