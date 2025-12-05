import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/errors/failures.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AuthEntity> login(String email, String password) async {
    try {
      return await remoteDataSource.login(email, password);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Something went wrong. Please retry.');
    }
  }
}

