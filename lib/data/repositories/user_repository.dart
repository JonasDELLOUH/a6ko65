

import '../models/user.dart';
import '../services/user_service.dart';

class UserRepository {
  final UserService _userService = UserService();

  Future<List<User>> getUser({required String email}) {
    try {
      Map<String, dynamic> filtre = {
        "email": email,
      };
      return _userService.fetchUser(filtre);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Future<List<User>> getUsers() {
    try {
      Map<String, dynamic> filtre = {
        "type": 'admin',
      };
      return _userService.fetchUser(filtre);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }

  }

  Future<Map<String, dynamic>> updateUser({required String email, required Map<String, dynamic> updateData}) async {
    try {

      Map<String, dynamic> filtre = {
        "email": email,
      };
      return await _userService.updateUser(filtre, updateData);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

}
