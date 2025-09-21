// import '../models/article.dart';
// import '../services/article_service.dart';
//
// class ArticleRepository {
//   final ArticleService _articleService = ArticleService();
//
//   Future<List<Article>> getArticles({Map<String, dynamic>? filtre}) {
//     return _articleService.fetchArticles(filtre: filtre);
//   }
//
//   Future<List<Article>> getArticlesByCreateurId({
//     required String idCreateur,
//     Map<String, dynamic>? filtre,
//   }) {
//     return _articleService.fetchByCreateurIdArticles(
//       idCreateur: idCreateur,
//       filtre: filtre,
//     );
//   }
//
//   Future<List<Article>> getArticlesByCategorieId({
//     required String idCat,
//     Map<String, dynamic>? filtre,
//   }) {
//     return _articleService.fetchArticlesByCategorieId(
//       idCat: idCat,
//       filtre: filtre,
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart';
import '../models/article.dart';
import '../services/article_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/connectivity_service.dart';

class ArticleRepository {
  final ArticleService _articleService = ArticleService();
  final CacheManager _cacheManager = DefaultCacheManager();
  final ConnectivityService _connectivityService = ConnectivityService();

  Future<List<Article>> getArticles({Map<String, dynamic>? filtre}) async {
    try {
      // Try fetching data from the service
      return await _articleService.fetchArticles(filtre: filtre);
    } catch (e) {
      if (e is ClientException &&
          e.message.contains("SocketException: Connection failed")) {
        // Handle the specific ClientException with SocketException
        final cachedData =
            await _cacheManager.getFileFromCache('articles_cache');
        if (cachedData != null) {
          print('Using cached data due to network error.');
          final List<dynamic> articleListJson =
              json.decode(cachedData.file.readAsStringSync())['data'];
          return _parseArticles(articleListJson);
        } else {
          // No cached data and network error
          throw Exception(
              'Network error: No cached data available and no internet connection.');
        }
      } else {
        // Rethrow other exceptions
        rethrow;
      }
    }
  }

  Future<List<Article>> getArticlesByCreateurId({
    required String idCreateur,
    Map<String, dynamic>? filtre,
  }) async {
    try {
      // Check for internet connection
      bool hasConnection = await _connectivityService.hasActiveConnection;

      final cacheKey = 'articles_createur_${idCreateur}';

      if (hasConnection) {
        // If internet connection is available, try to fetch from cache
        final cachedData = await _cacheManager.getFileFromCache(cacheKey);
        if (cachedData != null) {
          print('Using cached data for creator articles.');
          final List<dynamic> articleListJson =
              json.decode(cachedData.file.readAsStringSync())['data'];
          return _parseArticles(articleListJson);
        } else {
          print('No cached data found for creator with ID: $idCreateur');
          throw Exception(
              'No cached data available for creator with ID $idCreateur and no internet connection.');
        }
      } else {
        print(
            'No active internet connection for creator articles. $hasConnection');
        // If there is no internet connection, fetch data from the service
        return await _articleService.fetchByCreateurIdArticles(
          idCreateur: idCreateur,
          filtre: filtre,
        );
      }
    } catch (e, stackTrace) {
      print('Error fetching articles for creator ID $idCreateur: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Optionally rethrow the error after logging it
    }
  }

  Future<List<Article>> getArticlesByCategorieId({
    required String idCat,
    Map<String, dynamic>? filtre,
  }) async {
    // Check for internet connection
    bool hasConnection = await _connectivityService.hasActiveConnection;

    final cacheKey = 'articles_id_cat_${idCat}';

    print("connexion: $hasConnection");

    if (hasConnection) {
      // If no connection, try to fetch from cache
      final cachedData = await _cacheManager.getFileFromCache(cacheKey);
      if (cachedData != null) {
        print('Using cached data for category articles.');
        final List<dynamic> articleListJson =
            json.decode(cachedData.file.readAsStringSync())['data'];
        return _parseArticles(articleListJson);
      } else {
        throw Exception('No cached data available and no internet connection.');
      }
    } else {
      // If there is an internet connection, fetch data from the service
      return await _articleService.fetchArticlesByCategorieId(
        idCat: idCat,
        filtre: filtre,
      );
    }
  }

  List<Article> _parseArticles(List<dynamic> articleListJson) {
    List<Article> articles = [];
    for (var item in articleListJson) {
      try {
        final article = Article.fromJson(item);
        if (article != null) {
          articles.add(article);
        } else {
          print('Skipping invalid article.');
        }
      } catch (e) {
        print('Error parsing article 2: $e');
      }
    }
    return articles;
  }
}
