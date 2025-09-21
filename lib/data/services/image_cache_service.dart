import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'dart:io';

class ImageCacheService {
  final CacheManager _cacheManager = DefaultCacheManager();

  // Method to cache images for a given article
  Future<void> cacheArticleImages(List<String> imageUrls) async {
    try {
      for (String imageUrl in imageUrls) {
        if (imageUrl.isNotEmpty) {
          // Check if the image is already cached
          final fileInfo = await _cacheManager.getFileFromCache(imageUrl);
          if (fileInfo == null) {
            print('Caching image: $imageUrl');
            // If not cached, download and store the image in cache
            await _cacheManager.downloadFile(imageUrl);
          } else {
            print('Image already cached: $imageUrl');
          }
        }
      }
    } catch (e) {
      print('Error caching image: $e');
    }
  }

  // Method to get cached image file (if available)
  Future<File?> getCachedImage(String imageUrl) async {
    try {
      final fileInfo = await _cacheManager.getFileFromCache(imageUrl);
      if (fileInfo != null) {
        return fileInfo.file;
      } else {
        print('Image not found in cache: $imageUrl');
        return null;
      }
    } catch (e) {
      print('Error fetching cached image: $e');
      return null;
    }
  }

  // Clear the image cache
  Future<void> clearImageCache() async {
    try {
      await _cacheManager.emptyCache();
      print('Image cache cleared.');
    } catch (e) {
      print('Error clearing image cache: $e');
    }
  }
}
