import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {
  const AuthModel({required super.accessToken});

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final token = json['access_token']?.toString();
    if (token == null || token.isEmpty) {
      throw const FormatException('Missing token in response');
    }
    return AuthModel(accessToken: token);
  }
}

