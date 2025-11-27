class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final List<String> images;
  final int stock;
  final double? discount;
  final bool isFeatured;
  final double rating;
  final int reviewCount;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.images,
    this.stock = 0,
    this.discount,
    this.isFeatured = false,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  double get discountedPrice {
    if (discount != null && discount! > 0) {
      return price - (price * discount! / 100);
    }
    return price;
  }

  bool get hasDiscount => discount != null && discount! > 0;

  bool get inStock => stock > 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle both product and inventory data structures
    final isInventory = json.containsKey('itemCode') || json.containsKey('sellingPrice');

    // Parse images - handle both array of strings and array of objects
    List<String> parseImages(dynamic imagesData) {
      if (imagesData == null) return [];
      if (imagesData is List) {
        return imagesData.map((item) {
          if (item is String) {
            return item;
          } else if (item is Map<String, dynamic>) {
            // Extract URL from image object {url: '...', publicId: '...', isPrimary: bool}
            return item['url']?.toString() ?? '';
          }
          return '';
        }).where((url) => url.isNotEmpty).toList();
      }
      return [];
    }

    if (isInventory) {
      // Map from inventory structure
      return Product(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        price: (json['sellingPrice'] ?? json['costPrice'] ?? 0).toDouble(),
        category: json['category'] ?? '',
        images: parseImages(json['images']),
        stock: (json['quantity'] ?? 0) is int ? json['quantity'] : (json['quantity'] ?? 0).toInt(),
        discount: null, // Can be calculated if needed
        isFeatured: false,
        rating: 0.0,
        reviewCount: 0,
      );
    } else {
      // Map from product structure
      return Product(
        id: json['id'] ?? json['_id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        price: (json['price'] ?? 0).toDouble(),
        category: json['category'] ?? '',
        images: parseImages(json['images']),
        stock: json['stock'] ?? 0,
        discount: json['discount']?.toDouble(),
        isFeatured: json['isFeatured'] ?? false,
        rating: (json['rating'] ?? 0).toDouble(),
        reviewCount: json['reviewCount'] ?? 0,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'images': images,
      'stock': stock,
      'discount': discount,
      'isFeatured': isFeatured,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }
}
