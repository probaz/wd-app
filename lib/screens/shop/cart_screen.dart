import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/app_theme.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/custom_button.dart';
import '../../services/payment_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _addressController = TextEditingController();
  final _voucherController = TextEditingController();
  double _discount = 0;
  String _discountType = '';

  @override
  void dispose() {
    _addressController.dispose();
    _voucherController.dispose();
    super.dispose();
  }

  Future<void> _applyVoucher(ShopProvider provider) async {
    if (_voucherController.text.isEmpty) return;

    final result = await provider.validateVoucher(_voucherController.text);

    if (mounted) {
      if (result['success']) {
        setState(() {
          _discount = result['discount']?.toDouble() ?? 0;
          _discountType = result['discountType'] ?? '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Voucher applied'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Invalid voucher'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  double _calculateTotal(ShopProvider provider) {
    double subtotal = provider.cartTotal;
    if (_discountType == 'percentage') {
      return subtotal - (subtotal * _discount / 100);
    } else if (_discountType == 'fixed') {
      return subtotal - _discount;
    }
    return subtotal;
  }

  Future<void> _checkout(ShopProvider provider) async {
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter shipping address'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Calculate total amount
    final total = _calculateTotal(provider);

    // Process payment first
    final paymentService = PaymentService();
    final paymentResult = await paymentService.processCardPayment(
      amount: total,
      currency: 'usd',
      metadata: {
        'type': 'order',
        'items': provider.cartItemCount.toString(),
      },
    );

    if (!paymentResult.success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(paymentResult.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    // Payment successful, create order
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final result = await provider.createOrder(
      shippingAddress: _addressController.text,
      voucherCode: _voucherController.text.isNotEmpty ? _voucherController.text : null,
    );

    if (mounted) {
      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Order placed'),
          backgroundColor: result['success'] ? AppColors.success : AppColors.error,
        ),
      );

      if (result['success']) {
        Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final shopProvider = Provider.of<ShopProvider>(context);
    final cartProducts = shopProvider.getCartProducts();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: [
          if (shopProvider.cartItemCount > 0)
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear Cart'),
                    content: const Text('Remove all items from cart?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          shopProvider.clearCart();
                          Navigator.pop(context);
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Clear All'),
            ),
        ],
      ),
      body: cartProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: AppColors.grey300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.grey500,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/shop'),
                    child: const Text('Start Shopping'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartProducts.length,
                    itemBuilder: (context, index) {
                      final product = cartProducts[index];
                      final quantity = shopProvider.getCartQuantity(product.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Product Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: product.images.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: product.images.first,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Container(
                                            color: AppColors.grey100,
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            color: AppColors.grey100,
                                            child: const Icon(Icons.image),
                                          ),
                                        )
                                      : Container(
                                          color: AppColors.grey100,
                                          child: const Icon(Icons.shopping_bag),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Product Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            color: AppColors.shop,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Quantity Controls
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline),
                                          onPressed: () {
                                            if (quantity > 1) {
                                              shopProvider.updateCartQuantity(
                                                product.id,
                                                quantity - 1,
                                              );
                                            }
                                          },
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text(
                                            '$quantity',
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline),
                                          onPressed: () {
                                            if (quantity < product.stock) {
                                              shopProvider.updateCartQuantity(
                                                product.id,
                                                quantity + 1,
                                              );
                                            }
                                          },
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Remove Button
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color: AppColors.error,
                                onPressed: () {
                                  shopProvider.removeFromCart(product.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Checkout Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.grey900.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Voucher Code
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _voucherController,
                                decoration: const InputDecoration(
                                  hintText: 'Voucher code',
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _applyVoucher(shopProvider),
                              child: const Text('Apply'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Address
                        TextField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Shipping Address',
                            hintText: 'Enter your shipping address',
                            prefixIcon: Icon(Icons.location_on),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        // Total
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal:',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '\$${shopProvider.cartTotal.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        if (_discount > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Discount:',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppColors.success,
                                    ),
                              ),
                              Text(
                                _discountType == 'percentage'
                                    ? '-$_discount%'
                                    : '-\$${_discount.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppColors.success,
                                    ),
                              ),
                            ],
                          ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total:',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              '\$${_calculateTotal(shopProvider).toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.shop,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'Checkout (${shopProvider.cartItemCount} items)',
                          onPressed: () => _checkout(shopProvider),
                          backgroundColor: AppColors.shop,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
