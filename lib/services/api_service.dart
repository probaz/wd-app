import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import 'cache_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;
  final _storage = const FlutterSecureStorage();
  final _cacheService = CacheService();

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectionTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: ApiConstants.headers,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token to requests
          final token = await getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Handle 401 Unauthorized
          if (error.response?.statusCode == 401) {
            await clearToken();
            // Navigate to login - implement this based on your navigation
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Token Management
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> clearToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // User Management
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: 'user_id', value: userId);
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: 'user_id');
  }

  Future<String?> getCustomerId() async {
    return await getUserId();
  }

  Future<void> clearUserId() async {
    await _storage.delete(key: 'user_id');
  }

  // Generic HTTP Methods
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool useCache = false,
    Duration? cacheDuration,
  }) async {
    try {
      // Generate cache key
      final cacheKey = _generateCacheKey(path, queryParameters);

      // Try to get from cache if enabled
      if (useCache) {
        final cachedData = await _cacheService.getCachedData(cacheKey);
        if (cachedData != null) {
          return Response(
            requestOptions: RequestOptions(path: path),
            data: cachedData,
            statusCode: 200,
          );
        }
      }

      // Make actual request
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );

      // Cache the response if caching is enabled
      if (useCache && response.statusCode == 200) {
        await _cacheService.cacheData(
          cacheKey,
          response.data,
          maxAge: cacheDuration ?? const Duration(minutes: 30),
        );
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  String _generateCacheKey(String path, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return path;
    final sortedParams = params.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final paramString = sortedParams.map((e) => '${e.key}=${e.value}').join('&');
    return '$path?$paramString';
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // File upload
  Future<Response> uploadFile(
    String path, {
    required String filePath,
    required String fieldName,
    Map<String, dynamic>? data,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?data,
      });

      final response = await _dio.post(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Cache management
  Future<void> clearCache() async {
    await _cacheService.clearAllCache();
  }

  Future<void> clearSpecificCache(String path, Map<String, dynamic>? params) async {
    final cacheKey = _generateCacheKey(path, params);
    await _cacheService.clearCache(cacheKey);
  }
}
