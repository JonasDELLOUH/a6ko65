import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/createur.dart';
import '../../core/constants.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CreateurService {
  final String _baseUrl = Constants.baseUrl;
  final CacheManager _cacheManager = DefaultCacheManager();

  // Get a list of Createurs
  Future<List<Createur>> getCreateurs({Map<String, dynamic>? filtre}) async {
    try {
      final url = Uri.parse('$_baseUrl/api/createur/read');
      final cacheKey = 'createurs_cache'; // Cache key for createurs list

      // First, check if cached data exists
      final cachedData = await _cacheManager.getFileFromCache(cacheKey);

      if (cachedData != null) {
        print('Using cached data for createurs.');
        final List<dynamic> createurListJson = json.decode(cachedData.file.readAsStringSync())['data'];
        return _parseCreateurs(createurListJson);
      } else {
        // If no cached data, fetch from the server
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: json.encode({'filtre': {"valide": true}}),
        );

        if (response.statusCode == 200) {
          final responseData = json.decode(response.body);
          final List<dynamic> createurListJson = responseData['data'];

          // Cache the response data
          _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');
          // print('createurListJson: $createurListJson');
          return _parseCreateurs(createurListJson);
        } else {
          throw Exception('Échec de la récupération des createurs: ${response.body}');
        }
      }
    } catch (e) {
      print('Error fetching createurs: $e');
      throw Exception('Erreur lors de la récupération des createurs: $e');
    }
  }

  // Helper method to parse createurs from the JSON response
  List<Createur> _parseCreateurs(List<dynamic> createurListJson) {
    return createurListJson.map((json) => Createur.fromJson(json)).toList();
  }
}