import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/shop_service.dart';

class ShopProvider with ChangeNotifier {
  final ShopService _shopService = ShopService();

  List<Product> _products = [];
  List<Product> _featuredProducts = [];
  List<Product> _wishlist = [];
  final Map<String, int> _cart = {}; // productId -> quantity
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;
  final int _pageSize = 20;

  List<Product> get products => _products;
  List<Product> get featuredProducts => _featuredProducts;
  List<Product> get wishlist => _wishlist;
  Map<String, int> get cart => _cart;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  int get cartItemCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  double get cartTotal {
    double total = 0;
    _cart.forEach((productId, quantity) {
      final product = _products.firstWhere(
        (p) => p.id == productId,
        orElse: () => Product(
          id: '',
          name: '',
          description: '',
          price: 0,
          category: '',
          images: [],
        ),
      );
      total += product.discountedPrice * quantity;
    });
    return total;
  }

  // Load products (initial load)
  Future<void> loadProducts({String? category, String? search, bool useCache = true}) async {
    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();

    try {
      final newProducts = await _shopService.getProducts(
        category: category,
        search: search,
        page: _currentPage,
        limit: _pageSize,
        useCache: useCache,
      );
      _products = newProducts;
      _hasMore = newProducts.length >= _pageSize;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load products';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load more products (pagination)
  Future<void> loadMoreProducts({String? category, String? search}) async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      final newProducts = await _shopService.getProducts(
        category: category,
        search: search,
        page: _currentPage,
        limit: _pageSize,
        useCache: false, // Don't cache paginated results
      );

      if (newProducts.isEmpty || newProducts.length < _pageSize) {
        _hasMore = false;
      }

      _products.addAll(newProducts);
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _currentPage--; // Revert page increment on error
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Load featured products
  Future<void> loadFeaturedProducts() async {
    try {
      _featuredProducts = await _shopService.getFeaturedProducts();
      notifyListeners();
    } catch (e) {
      // Silently fail for featured products
    }
  }

  // Load wishlist
  Future<void> loadWishlist() async {
    try {
      _wishlist = await _shopService.getWishlist();
      notifyListeners();
    } catch (e) {
      // Silently fail
    }
  }

  // Add to wishlist
  Future<Map<String, dynamic>> addToWishlist(String productId) async {
    final result = await _shopService.addToWishlist(productId);
    if (result['success']) {
      await loadWishlist();
    }
    return result;
  }

  // Remove from wishlist
  Future<Map<String, dynamic>> removeFromWishlist(String productId) async {
    final result = await _shopService.removeFromWishlist(productId);
    if (result['success']) {
      await loadWishlist();
    }
    return result;
  }

  // Check if product is in wishlist
  bool isInWishlist(String productId) {
    return _wishlist.any((p) => p.id == productId);
  }

  // Cart Management
  void addToCart(String productId, {int quantity = 1}) {
    if (_cart.containsKey(productId)) {
      _cart[productId] = _cart[productId]! + quantity;
    } else {
      _cart[productId] = quantity;
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  void updateCartQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      _cart.remove(productId);
    } else {
      _cart[productId] = quantity;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  List<Product> getCartProducts() {
    return _products.where((p) => _cart.containsKey(p.id)).toList();
  }

  int getCartQuantity(String productId) {
    return _cart[productId] ?? 0;
  }

  // Create order
  Future<Map<String, dynamic>> createOrder({
    required String shippingAddress,
    String? voucherCode,
  }) async {
    final items = _cart.entries.map((entry) => {
      'productId': entry.key,
      'quantity': entry.value,
    }).toList();

    final result = await _shopService.createOrder(
      items: items,
      shippingAddress: shippingAddress,
      voucherCode: voucherCode,
    );

    if (result['success']) {
      clearCart();
    }

    return result;
  }

  // Validate voucher
  Future<Map<String, dynamic>> validateVoucher(String code) async {
    return await _shopService.validateVoucher(code);
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
