// import 'dart:convert';
// import 'package:flutter_cache_manager/flutter_cache_manager.dart';
// import 'package:http/http.dart' as http;
// import '../models/article.dart';
// import '../../core/constants.dart';

// class ArticleService {
//   final String _baseUrl = Constants.baseUrl;
//   final CacheManager _cacheManager = DefaultCacheManager();

//   Future<List<Article>> fetchArticles({Map<String, dynamic>? filtre}) async {
//     try {
//       final url = Uri.parse('$_baseUrl/api/article/read');
//       final cacheKey = 'articles_cache'; // Cache key

//       // First, check if cached data exists
//       final cachedData = await _cacheManager.getFileFromCache(cacheKey);

//       if (cachedData != null) {
//         print('Using cached data for articles.');
//         final List<dynamic> articleListJson = json.decode(cachedData.file.readAsStringSync())['data'];
//         return _parseArticles(articleListJson);
//       } else {
//         // If no cached data, fetch from the server
//         final response = await http.post(
//           url,
//           headers: {
//             'Content-Type': 'application/json; charset=UTF-8',
//           },
//           body: json.encode({
//             'filtre': {
//               'statutarticle': true,
//               ...?filtre,
//             },
//           }),
//         );

//         if (response.statusCode == 200) {
//           final responseData = json.decode(response.body);
//           final List<dynamic> articleListJson = responseData['data'];

//           // Cache the response data
//           _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');
//           return _parseArticles(articleListJson);
//         } else {
//           throw Exception('Failed to fetch articles: ${response.body}');
//         }
//       }
//     } catch (e) {
//       print('Error fetching articles: $e');
//       throw Exception('Error fetching articles: $e');
//     }
//   }

//   Future<List<Article>> fetchByCreateurIdArticles({required String idCreateur, Map<String, dynamic>? filtre}) async {
//     try {
//       final url = Uri.parse('$_baseUrl/api/article/read');
//       final cacheKey = 'articles_createur_${idCreateur}'; // Unique cache key based on creator ID

//       final cachedData = await _cacheManager.getFileFromCache(cacheKey);

//       if (cachedData != null) {
//         print('Using cached data for creator articles.');
//         final List<dynamic> articleListJson = json.decode(cachedData.file.readAsStringSync())['data'];
//         return _parseArticles(articleListJson);
//       } else {
//         final response = await http.post(
//           url,
//           headers: {
//             'Content-Type': 'application/json; charset=UTF-8',
//           },
//           body: json.encode({
//             'filtre': {
//               'idCreateur': idCreateur,
//               'statutarticle': true,
//               ...?filtre,
//             },
//           }),
//         );

//         if (response.statusCode == 200) {
//           final responseData = json.decode(response.body);
//           final List<dynamic> articleListJson = responseData['data'];

//           // Cache the response data
//           _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');
//           return _parseArticles(articleListJson);
//         } else {
//           throw Exception('Failed to fetch creator articles: ${response.body}');
//         }
//       }
//     } catch (e) {
//       print('Error fetching creator articles: $e');
//       throw Exception('Error fetching creator articles: $e');
//     }
//   }

//   Future<List<Article>> fetchArticlesByCategorieId({required String idCat, Map<String, dynamic>? filtre}) async {
//     try {
//       final url = Uri.parse('$_baseUrl/api/article/read');
//       final cacheKey = 'articles_id_cat_${idCat}';

//       final cachedData = await _cacheManager.getFileFromCache(cacheKey);

//       if (cachedData != null) {
//         print('Using cached data for creator articles.');
//         final List<dynamic> articleListJson = json.decode(cachedData.file.readAsStringSync())['data'];
//         return _parseArticles(articleListJson);
//       } else {
//         final response = await http.post(
//           url,
//           headers: {
//             'Content-Type': 'application/json; charset=UTF-8',
//           },
//           body: json.encode({
//             'filtre': {
//               'idCat': idCat,
//               ...?filtre,
//             },
//           }),
//         );

//         if (response.statusCode == 200) {
//           final responseData = json.decode(response.body);
//           final List<dynamic> articleListJson = responseData['data'];

//           // Cache the response data
//           _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');
//           return _parseArticles(articleListJson);
//         } else {
//           throw Exception('Failed to fetch category articles: ${response.body}');
//         }
//       }
//     } catch (e) {
//       print('Error fetching category articles: $e');
//       throw Exception('Error fetching category articles: $e');
//     }
//   }

//   Future<Article?> fetchOneArticleById({required String id, Map<String, dynamic>? filtre}) async {
//     try {
//       final url = Uri.parse('$_baseUrl/api/article/read/$id');
//       final cacheKey = 'article_$id'; // Cache key for a single article

//       final cachedData = await _cacheManager.getFileFromCache(cacheKey);

//       if (cachedData != null) {
//         print('Using cached data for article $id.');
//         final articleJson = json.decode(cachedData.file.readAsStringSync())['data'][0];
//         return Article.fromJson(articleJson);
//       } else {
//         final response = await http.post(
//           url,
//           headers: {
//             'Content-Type': 'application/json',
//           },
//           body: json.encode({'filtre': filtre}),
//         );

//         if (response.statusCode == 200) {
//           final responseData = json.decode(response.body);

//           // Cache the response data
//           _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');

//           // Check if there's at least one article in the response and return the first one
//           if (responseData['data'].isNotEmpty) {
//             final article = Article.fromJson(responseData['data'][0]);
//             return article;
//           } else {
//             print('No article found for the given ID.');
//             return null; // No article found
//           }
//         } else {
//           throw Exception('Failed to fetch article: ${response.body}');
//         }
//       }
//     } catch (e) {
//       print('Error fetching article: $e');
//       throw Exception('Error fetching article: $e');
//     }
//   }

//   // Method to parse article list
//   List<Article> _parseArticles(List<dynamic> articleListJson) {
//     List<Article> articles = [];
//     for (var item in articleListJson) {
//       try {
//         final article = Article.fromJson(item);
//         if (article != null) {
//           articles.add(article);
//           _cacheArticleImages(article); // Cache article images when parsing
//         } else {
//           print('Skipping invalid article.');
//         }
//       } catch (e) {
//         print('Error parsing article: $e');
//       }
//     }
//     return articles;
//   }

//   // Cache the images for an article
//   Future<void> _cacheArticleImages(Article article) async {
//     try {
//       // List of image URLs to cache
//       final imageUrls = [
//         article.images.i1,
//         article.images.i2,
//         article.images.i3,
//         article.images.v1
//       ].where((url) => url != null && url.isNotEmpty).cast<String>();

//       for (String imageUrl in imageUrls) {
//         if (imageUrl.isNotEmpty) {
//           // Check if the image is already cached
//           final fileInfo = await _cacheManager.getFileFromCache(imageUrl);
//           if (fileInfo == null) {
//             print('Caching image: $imageUrl');
//             // Fetch and cache the image if not already cached
//             await _cacheManager.downloadFile(imageUrl);
//           }
//         }
//       }
//     } catch (e) {
//       print('Error caching images: $e');
//     }
//   }

//   // Clear cached data (for articles and images)
//   Future<void> clearCache() async {
//     try {
//       await _cacheManager.emptyCache();
//       print('Cache cleared.');
//     } catch (e) {
//       print('Error clearing cache: $e');
//     }
//   }
// }

import 'dart:convert';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import '../models/article.dart';
import '../../core/constants.dart';
import 'image_cache_service.dart';

class ArticleService {
  final String _baseUrl = Constants.baseUrl;
  final cacheKey = 'articles_cache';
  final CacheManager _cacheManager = DefaultCacheManager();
  final ImageCacheService _imageCacheService = ImageCacheService();

  // Fetch articles from the server
  Future<List<Article>> fetchArticles({Map<String, dynamic>? filtre}) async {
    try {
      final url = Uri.parse('$_baseUrl/api/article/read');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({
          'filtre': {
            'statutarticle': true,
            ...?filtre,
          },
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> articleListJson = responseData['data'];
        List<Article> articles = _parseArticles(articleListJson);

        _cacheManager.putFile(cacheKey, utf8.encode(response.body), fileExtension: 'json');
        print('Caching data for articles.');
        await _cacheArticleImages(articles);

        return articles;
      } else {
        throw Exception('Failed to fetch articles: ${response.body}');
      }
    } catch (e) {
      print('Error fetching articles: $e');
      throw Exception('Error fetching articles: $e');
    }
  }

  // Fetch articles by creator ID from the server
  Future<List<Article>> fetchByCreateurIdArticles({
    required String idCreateur,
    Map<String, dynamic>? filtre,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/api/article/read');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({
          'filtre': {
            'idCreateur': idCreateur,
            'statutarticle': true,
            ...?filtre,
          },
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> articleListJson = responseData['data'];
        List<Article> articles = _parseArticles(articleListJson);

        // Cache images for the articles
        await _cacheArticleImages(articles);

        return articles;
      } else {
        throw Exception('Failed to fetch creator articles: ${response.body}');
      }
    } catch (e) {
      print('Error fetching creator articles: $e');
      throw Exception('Error fetching creator articles: $e');
    }
  }

  // Fetch articles by category ID from the server
  Future<List<Article>> fetchArticlesByCategorieId({
    required String idCat,
    Map<String, dynamic>? filtre,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/api/article/read');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({
          'filtre': {
            'idCat': idCat,
            ...?filtre,
          },
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> articleListJson = responseData['data'];
        List<Article> articles = _parseArticles(articleListJson);

        // Cache images for the articles
        await _cacheArticleImages(articles);

        return articles;
      } else {
        throw Exception('Failed to fetch category articles: ${response.body}');
      }
    } catch (e) {
      print('Error fetching category articles: $e');
      throw Exception('Error fetching category articles: $e');
    }
  }

  // Helper method to parse articles from JSON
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
      } catch (e, stackTrace) {
        // Print the error and the stack trace for better debugging
        print('Error parsing article 3: $e');
        // print('Stack trace: $stackTrace');
      }
    }
    return articles;
  }

  // Method to cache images for the articles
  Future<void> _cacheArticleImages(List<Article> articles) async {
    try {
      // Collect all image URLs from the articles
      List<String> imageUrls = [];
      for (var article in articles) {
        imageUrls.addAll([
          article.images.i1 ?? '',
          article.images.i2 ?? '',
          article.images.i3 ?? '',
          article.images.v1 ?? ''
        ]);
      }

      // Cache the images
      await _imageCacheService.cacheArticleImages(imageUrls);
    } catch (e) {
      print('Error caching article images: $e');
    }
  }
}
