import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'dart:convert';

// Initialize Dio
final dio = Dio();

// Set up Dio Cache Interceptor with Cache Options
void setupDio() {
  var cacheStore;
  dio.interceptors.add(DioCacheInterceptor(
    options: CacheOptions(
      store: cacheStore, // Or any storage solution
      maxStale: Duration(days: 1), // Cache for 1 day
      hitCacheOnErrorCodes: [401, 403], // Avoid using cache for these statuses
    ),
  ));
}
