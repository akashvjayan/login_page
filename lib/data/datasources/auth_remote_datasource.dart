import '../../core/network/network_client.dart';
import '../../core/constants/api_constants.dart';
import '../models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final NetworkClient networkClient;

  AuthRemoteDataSourceImpl({required this.networkClient});

  @override
  Future<AuthModel> login(String email, String password) async {
    final response = await networkClient.post(
      ApiConstants.loginEndpoint,
      {
        'email': email.trim(),
        'password': password,
      },
    );
    return AuthModel.fromJson(response);
  }
}

