import 'dart:async';
import '../../core/errors/failures.dart';
import '../../core/network/network_client.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';

class LoginController {
  final LoginUseCase loginUseCase;
  final _isSubmittingController = StreamController<bool>.broadcast();
  final _messageController = StreamController<String?>.broadcast();
  
  bool _obscurePassword = true;
  bool _isSuccess = false;
  String? _errorMessage;

  LoginController({LoginUseCase? loginUseCase})
      : loginUseCase = loginUseCase ?? _createDefaultUseCase();

  static LoginUseCase _createDefaultUseCase() {
    // This will be injected via dependency injection
    // For now, we'll create it directly
    final networkClient = NetworkClient();
    final remoteDataSource = AuthRemoteDataSourceImpl(networkClient: networkClient);
    final repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);
    return LoginUseCase(repository: repository);
  }

  bool _isSubmitting = false;

  bool get obscurePassword => _obscurePassword;
  bool get isSubmitting => _isSubmitting;
  bool get isSuccess => _isSuccess;
  String? get errorMessage => _errorMessage;

  Stream<bool> get isSubmittingStream => _isSubmittingController.stream;
  Stream<String?> get messageStream => _messageController.stream;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
  }

  Future<LoginResult> login(String email, String password) async {
    _isSubmitting = true;
    _isSubmittingController.add(true);
    _messageController.add(null);
    _isSuccess = false;
    _errorMessage = null;

    try {
      final authEntity = await loginUseCase(email, password);
      _isSubmitting = false;
      _isSubmittingController.add(false);
      _isSuccess = true;
      _messageController.add('Authenticated! Token: ${authEntity.accessToken.substring(0, 12)}...');
      return LoginResult.success();
    } on Failure catch (failure) {
      _isSubmitting = false;
      _isSubmittingController.add(false);
      _isSuccess = false;
      _errorMessage = failure.message;
      _messageController.add(failure.message);
      return LoginResult.failure(failure.message);
    } catch (e) {
      _isSubmitting = false;
      _isSubmittingController.add(false);
      _isSuccess = false;
      _errorMessage = 'Something went wrong. Please retry.';
      _messageController.add(_errorMessage);
      return LoginResult.failure(_errorMessage);
    }
  }

  void dispose() {
    _isSubmittingController.close();
    _messageController.close();
  }
}

class LoginResult {
  final bool isSuccess;
  final String? errorMessage;

  LoginResult.success() : isSuccess = true, errorMessage = null;
  LoginResult.failure(this.errorMessage) : isSuccess = false;
}

