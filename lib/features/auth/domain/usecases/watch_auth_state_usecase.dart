import 'package:injectable/injectable.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class WatchAuthState {
  final AuthRepository repository;

  WatchAuthState(this.repository);

  Stream<AppUser?> call() {
    return repository.authStateChanges;
  }
}
