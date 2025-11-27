import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/product_model.dart';
import 'api_service.dart';

class ShopService {
  final ApiService _apiService = ApiService();

  // Get all products
  Future<List<Product>> getProducts({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    bool useCache = true,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (category != null && category != 'All') {
        queryParams['category'] = category;
      }

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      print('Fetching products from: ${ApiConstants.products}');
      print('Query params: $queryParams');

      final response = await _apiService.get(
        ApiConstants.products,
        queryParameters: queryParams,
        useCache: useCache,
        cacheDuration: const Duration(minutes: 15),
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200) {
        // Handle multiple response formats:
        // {items: [...]} or {inventories: [...]} or {products: [...]} or {data: [...]} or direct array
        final dynamic responseData = response.data;
        final List<dynamic> data;

        if (responseData is Map<String, dynamic>) {
          data = responseData['items'] ??
                 responseData['inventories'] ??
                 responseData['products'] ??
                 responseData['data'] ??
                 [];
        } else if (responseData is List) {
          data = responseData;
        } else {
          print('Unexpected response format: ${responseData.runtimeType}');
          throw Exception('Unexpected response format');
        }

        print('Found ${data.length} items');
        return data.map((json) => Product.fromJson(json)).toList();
      }

      print('Non-200 response: ${response.statusCode}');
      throw Exception('Failed to load products: ${response.statusCode}');
    } catch (e) {
      print('Error fetching products: $e');
      rethrow; // Re-throw to let provider handle the error
    }
  }

  // Get featured products
  Future<List<Product>> getFeaturedProducts({bool useCache = true}) async {
    try {
      final response = await _apiService.get(
        ApiConstants.featuredProducts,
        useCache: useCache,
        cacheDuration: const Duration(hours: 1),
      );

      print('Featured products response status: ${response.statusCode}');
      print('Featured products response data: ${response.data}');

      if (response.statusCode == 200) {
        // Handle multiple response formats:
        // {items: [...]} or {inventories: [...]} or {products: [...]} or {data: [...]} or direct array
        final dynamic responseData = response.data;
        final List<dynamic> data;

        if (responseData is Map<String, dynamic>) {
          data = responseData['items'] ??
                 responseData['inventories'] ??
                 responseData['products'] ??
                 responseData['data'] ??
                 [];
        } else if (responseData is List) {
          data = responseData;
        } else {
          print('Unexpected featured products response format: ${responseData.runtimeType}');
          return [];
        }

        print('Found ${data.length} featured items');
        return data.map((json) => Product.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching featured products: $e');
      return [];
    }
  }

  // Get product details
  Future<Product?> getProductDetails(String productId) async {
    try {
      final response = await _apiService.get('${ApiConstants.products}/$productId');

      if (response.statusCode == 200) {
        return Product.fromJson(response.data['product'] ?? response.data);
      }
      return null;
    } catch (e) {
      print('Error fetching product details: $e');
      return null;
    }
  }

  // Search products
  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _apiService.get(
        ApiConstants.productSearch,
        queryParameters: {'q': query},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['products'] ?? response.data;
        return data.map((json) => Product.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error searching products: $e');
      return [];
    }
  }

  // Create order
  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required String shippingAddress,
    String? voucherCode,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.orders,
        data: {
          'items': items,
          'shippingAddress': shippingAddress,
          'voucherCode': voucherCode,
        },
      );

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': response.data['message'] ?? 'Order created successfully',
        'order': response.data['order'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to create order',
      };
    }
  }

  // Get my orders
  Future<List<dynamic>> getMyOrders() async {
    try {
      final response = await _apiService.get(ApiConstants.myOrders);

      if (response.statusCode == 200) {
        return response.data['orders'] ?? response.data ?? [];
      }
      return [];
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  // Get order details
  Future<Map<String, dynamic>?> getOrderDetails(String orderId) async {
    try {
      final response = await _apiService.get('${ApiConstants.orders}/$orderId');

      if (response.statusCode == 200) {
        return response.data['order'] ?? response.data;
      }
      return null;
    } catch (e) {
      print('Error fetching order details: $e');
      return null;
    }
  }

  // Get wishlist
  Future<List<Product>> getWishlist() async {
    try {
      final response = await _apiService.get(ApiConstants.wishlist);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['wishlist'] ?? response.data;
        return data.map((json) => Product.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching wishlist: $e');
      return [];
    }
  }

  // Add to wishlist
  Future<Map<String, dynamic>> addToWishlist(String productId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.wishlist}/$productId',
      );

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': response.data['message'] ?? 'Added to wishlist',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to add to wishlist',
      };
    }
  }

  // Remove from wishlist
  Future<Map<String, dynamic>> removeFromWishlist(String productId) async {
    try {
      final response = await _apiService.delete(
        '${ApiConstants.wishlist}/$productId',
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Removed from wishlist',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Failed to remove from wishlist',
      };
    }
  }

  // Validate voucher
  Future<Map<String, dynamic>> validateVoucher(String code) async {
    try {
      final response = await _apiService.post(
        ApiConstants.validateVoucher,
        data: {'code': code},
      );

      return {
        'success': response.statusCode == 200,
        'message': response.data['message'] ?? 'Voucher is valid',
        'discount': response.data['discount'],
        'discountType': response.data['discountType'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Invalid voucher code',
      };
    }
  }
}
