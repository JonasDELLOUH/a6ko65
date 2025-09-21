import 'dart:convert';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import '../../core/constants.dart';
import '../models/user.dart';

class UserService {
  final String _baseUrl = Constants.baseUrl;
  final CacheManager _cacheManager = DefaultCacheManager();

  // Fetch a user by their ID with caching
  Future<List<User>> fetchUser(Map<String, dynamic> filtre) async {
    try {
      final url = Uri.parse('$_baseUrl/api/user/read');
      final cacheKey = 'user_cache_${json.encode(filtre)}'; // Cache key based on the filter

      // Check if cached data exists
      final cachedData = await _cacheManager.getFileFromCache(cacheKey);

      if (cachedData != null) {
        print('Using cached user data.');
        final List<dynamic> userDataJson = json.decode(cachedData.file.readAsStringSync())['data'];

        List<User> users = [];
        for (var item in userDataJson) {
          try {
            final user = User.fromJson(item);
            if (user != null) {
              users.add(user);
            } else {
              print('Skipping invalid user.');
            }
          } catch (e) {
            print('Error parsing user: $e');
          }
        }
        return users;
      } else {
        // If no cached data, fetch from the server
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: json.encode({'filtre': filtre}),
        );

        if (response.statusCode == 200) {
          final responseData = json.decode(response.body);
          final List<dynamic> userDataJson = responseData['data'];

          // Cache the response data
          _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');

          List<User> users = [];
          for (var item in userDataJson) {
            try {
              final user = User.fromJson(item);
              if (user != null) {
                users.add(user);
              } else {
                print('Skipping invalid user.');
              }
            } catch (e) {
              print('Error parsing user: $e');
            }
          }
          return users;
        } else {
          throw Exception('Failed to fetch user: ${response.body}');
        }
      }
    } catch (e) {
      print('Error fetching user: $e');
      throw Exception('Error fetching user: $e');
    }
  }


  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> filtre, Map<String, dynamic> updateData) async {
    try {
      final url = Uri.parse('$_baseUrl/api/user/role');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({
          'filtre': filtre,
          'updateData': updateData,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        final cacheKey = 'user_cache_${json.encode(filtre)}';
        await _cacheManager.removeFile(cacheKey);


        return responseData;
      } else {
        throw Exception('Failed to update user: ${response.body}');
      }
    } catch (e) {
      print('Error updating user: $e');
      throw Exception('Error updating user: $e');
    }
  }
}
