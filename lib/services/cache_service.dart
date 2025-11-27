import 'dart:convert';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;

  CacheService._internal();

  // Cache manager for images and files
  static final CacheManager cacheManager = CacheManager(
    Config(
      'womensden_cache',
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 200,
    ),
  );

  // Cache API responses in memory and SharedPreferences
  final Map<String, CachedData> _memoryCache = {};
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save data to cache
  Future<void> cacheData(
    String key,
    dynamic data, {
    Duration? maxAge,
  }) async {
    final cacheExpiry = DateTime.now().add(maxAge ?? const Duration(hours: 1));
    final cachedData = CachedData(
      data: data,
      timestamp: DateTime.now(),
      expiry: cacheExpiry,
    );

    // Store in memory
    _memoryCache[key] = cachedData;

    // Store in SharedPreferences for persistence
    if (_prefs != null) {
      try {
        final jsonString = jsonEncode({
          'data': data,
          'timestamp': cachedData.timestamp.toIso8601String(),
          'expiry': cachedData.expiry.toIso8601String(),
        });
        await _prefs!.setString('cache_$key', jsonString);
      } catch (e) {
        // If data is not JSON serializable, skip persistent cache
      }
    }
  }

  // Get data from cache
  Future<dynamic> getCachedData(String key) async {
    // Check memory cache first
    if (_memoryCache.containsKey(key)) {
      final cached = _memoryCache[key]!;
      if (!cached.isExpired) {
        return cached.data;
      } else {
        _memoryCache.remove(key);
      }
    }

    // Check persistent cache
    if (_prefs != null) {
      final jsonString = _prefs!.getString('cache_$key');
      if (jsonString != null) {
        try {
          final json = jsonDecode(jsonString);
          final expiry = DateTime.parse(json['expiry']);

          if (DateTime.now().isBefore(expiry)) {
            // Cache is still valid
            final cachedData = CachedData(
              data: json['data'],
              timestamp: DateTime.parse(json['timestamp']),
              expiry: expiry,
            );
            _memoryCache[key] = cachedData;
            return json['data'];
          } else {
            // Cache expired, remove it
            await _prefs!.remove('cache_$key');
          }
        } catch (e) {
          // Failed to parse, remove corrupted cache
          await _prefs!.remove('cache_$key');
        }
      }
    }

    return null;
  }

  // Check if cache exists and is valid
  Future<bool> hasCachedData(String key) async {
    final data = await getCachedData(key);
    return data != null;
  }

  // Clear specific cache
  Future<void> clearCache(String key) async {
    _memoryCache.remove(key);
    if (_prefs != null) {
      await _prefs!.remove('cache_$key');
    }
  }

  // Clear all cache
  Future<void> clearAllCache() async {
    _memoryCache.clear();
    if (_prefs != null) {
      final keys = _prefs!.getKeys();
      for (final key in keys) {
        if (key.startsWith('cache_')) {
          await _prefs!.remove(key);
        }
      }
    }
    await cacheManager.emptyCache();
  }

  // Get cache age
  Future<Duration?> getCacheAge(String key) async {
    if (_memoryCache.containsKey(key)) {
      return DateTime.now().difference(_memoryCache[key]!.timestamp);
    }

    if (_prefs != null) {
      final jsonString = _prefs!.getString('cache_$key');
      if (jsonString != null) {
        try {
          final json = jsonDecode(jsonString);
          final timestamp = DateTime.parse(json['timestamp']);
          return DateTime.now().difference(timestamp);
        } catch (e) {
          return null;
        }
      }
    }

    return null;
  }

  // Preload critical data
  Future<void> preloadCache(List<String> keys) async {
    for (final key in keys) {
      await getCachedData(key);
    }
  }
}

class CachedData {
  final dynamic data;
  final DateTime timestamp;
  final DateTime expiry;

  CachedData({
    required this.data,
    required this.timestamp,
    required this.expiry,
  });

  bool get isExpired => DateTime.now().isAfter(expiry);
}
