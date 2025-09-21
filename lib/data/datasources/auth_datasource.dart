import 'dart:convert';

import '../../core/network_service.dart';
import '../../domain/entities/user_model.dart';

class AuthDataSource {
  final NetworkService _networkService = NetworkService();

  Future<UserG> authenticateWithGoogle(String token) async {
    final response = await _networkService.post('/api/auth/callback/google', {'token': token});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return UserG.fromJson(data);
    } else {
      throw Exception('Authentication failed');
    }
  }
}
