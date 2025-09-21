import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/categorie.dart';
import '../../core/constants.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CategorieService {
  final String _baseUrl = Constants.baseUrl;
  final CacheManager _cacheManager = DefaultCacheManager();


  Future<List<Categorie>> getCategories({Map<String, dynamic>? filtre}) async {
    try {
      final url = Uri.parse('$_baseUrl/api/categorie/read');
      final cacheKey = 'categories_cache';

      final cachedData = await _cacheManager.getFileFromCache(cacheKey);

      if (cachedData != null) {
        print('Using cached data for categories.');
        final List<dynamic> categorieListJson = json.decode(cachedData.file.readAsStringSync())['data'];
        return _parseCategories(categorieListJson);
      } else {
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: json.encode(filtre ?? {}),
        );

        if (response.statusCode == 200) {
          final responseData = json.decode(response.body);
          final List<dynamic> categorieListJson = responseData['data'];

          // Cache the response data
          _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');
          // print('categorieListJson: $categorieListJson');
          return _parseCategories(categorieListJson);
        } else {
          throw Exception('Échec de la récupération des catégories: ${response.body}');
        }
      }
    } catch (e) {
      print('Error fetching categories: $e');
      throw Exception('Erreur lors de la récupération des catégories: $e');
    }
  }

  List<Categorie> _parseCategories(List<dynamic> categorieListJson) {
    return categorieListJson.map((json) => Categorie.fromJson(json)).toList();
  }
}
