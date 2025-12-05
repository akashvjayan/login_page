import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../errors/failures.dart';

class NetworkClient {
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConstants.baseUrl}$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else if (response.statusCode == 401) {
        throw const ServerFailure('Invalid email or password');
      } else {
        throw ServerFailure('Unexpected error (${response.statusCode})');
      }
    } on SocketException {
      throw const NetworkFailure('Network error. Check your connection.');
    } on TimeoutException {
      throw const TimeoutFailure('Request timed out. Try again.');
    } on http.ClientException {
      throw const NetworkFailure('Network error. Check your connection.');
    } catch (e) {
      if (e is Failure) rethrow;
      if (e is FormatException) {
        throw const FormatFailure('Server response could not be read.');
      }
      throw ServerFailure('Something went wrong. Please retry.');
    }
  }
}

