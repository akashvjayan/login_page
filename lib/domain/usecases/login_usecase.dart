import '../entities/auth_entity.dart';
import '../repositories/auth_repository.dart';
import '../../core/errors/failures.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase({required this.repository});

  Future<AuthEntity> call(String email, String password) async {
    try {
      return await repository.login(email, password);
    } on Failure {
      rethrow;
    }
  }
}

