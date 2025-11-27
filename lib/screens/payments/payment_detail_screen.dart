import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/payment_record_service.dart';

class PaymentDetailScreen extends StatefulWidget {
  final String paymentId;

  const PaymentDetailScreen({super.key, required this.paymentId});

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  final PaymentRecordService _paymentService = PaymentRecordService();

  PaymentRecord? _payment;
  bool _loading = true;
  String? _error;
  bool _emailingSending = false;

  @override
  void initState() {
    super.initState();
    _loadPaymentDetails();
  }

  Future<void> _loadPaymentDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final payment = await _paymentService.getPaymentDetails(widget.paymentId);

      setState(() {
        _payment = payment;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _emailReceipt() async {
    setState(() {
      _emailingSending = true;
    });

    try {
      final success = await _paymentService.emailReceipt(widget.paymentId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Receipt sent to your email!'
                  : 'Failed to send receipt',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _emailingSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Details'),
        actions: [
          if (_payment?.receiptGenerated == true)
            IconButton(
              icon: _emailingSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.email),
              onPressed: _emailingSending ? null : _emailReceipt,
              tooltip: 'Email Receipt',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPaymentDetails,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_payment == null) {
      return const Center(child: Text('Payment not found'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReceiptHeader(),
          const SizedBox(height: 24),
          _buildPaymentInfo(),
          const SizedBox(height: 24),
          _buildItemsList(),
          const SizedBox(height: 24),
          _buildTotals(),
          const SizedBox(height: 24),
          _buildPaymentMethod(),
          if (_payment!.changeAmount > 0) ...[
            const SizedBox(height: 24),
            _buildChangeInfo(),
          ],
          if (_payment!.splitPayments.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildSplitPayments(),
          ],
        ],
      ),
    );
  }

  Widget _buildReceiptHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade400, Colors.purple.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long,
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          const Text(
            "Women's Den",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _getBusinessUnitName(_payment!.businessUnit),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  _payment!.receiptNumber ?? _payment!.paymentNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  PaymentRecordService.formatDateTime(_payment!.paymentDate),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            _buildInfoRow('Description', _payment!.description),
            const SizedBox(height: 12),
            _buildInfoRow('Payment Type', _getPaymentTypeName(_payment!.paymentType)),
            const SizedBox(height: 12),
            _buildInfoRow('Status', _payment!.status.toUpperCase(),
                statusColor: PaymentRecordService.getPaymentStatusColor(_payment!.status)),
            if (_payment!.processedBy != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow('Processed By', _payment!.processedBy!.fullName),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Items',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _payment!.items.length,
              separatorBuilder: (context, index) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final item = _payment!.items[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.quantity} x ${PaymentRecordService.formatCurrency(item.unitPrice)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      PaymentRecordService.formatCurrency(item.totalPrice),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotals() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTotalRow('Subtotal', _payment!.subtotal),
            if (_payment!.discount > 0) ...[
              const SizedBox(height: 12),
              _buildTotalRow('Discount', -_payment!.discount, isDiscount: true),
            ],
            if (_payment!.tax > 0) ...[
              const SizedBox(height: 12),
              _buildTotalRow('Tax (${_payment!.taxRate}%)', _payment!.tax),
            ],
            const Divider(height: 24),
            _buildTotalRow(
              'Total',
              _payment!.totalAmount,
              isTotal: true,
            ),
            const SizedBox(height: 12),
            _buildTotalRow('Amount Paid', _payment!.amountPaid, isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethod() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Icon(
                  PaymentRecordService.getPaymentMethodIcon(_payment!.paymentMethod),
                  size: 32,
                  color: Colors.purple,
                ),
                const SizedBox(width: 16),
                Text(
                  _getPaymentMethodName(_payment!.paymentMethod),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (_payment!.paymentReference != null) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reference:',
                    style: TextStyle(color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: _payment!.paymentReference!),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reference copied to clipboard')),
                      );
                    },
                    child: Row(
                      children: [
                        Text(
                          _payment!.paymentReference!,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChangeInfo() {
    return Card(
      color: _payment!.changeHandling == 'added_to_account'
          ? Colors.green.shade50
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _payment!.changeHandling == 'added_to_account'
                  ? Icons.account_balance_wallet
                  : Icons.money_off,
              color: _payment!.changeHandling == 'added_to_account'
                  ? Colors.green
                  : Colors.grey,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    PaymentRecordService.formatCurrency(_payment!.changeAmount),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _payment!.changeHandling == 'added_to_account'
                        ? 'Added to your account'
                        : 'Returned as cash',
                    style: TextStyle(
                      fontSize: 12,
                      color: _payment!.changeHandling == 'added_to_account'
                          ? Colors.green.shade700
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitPayments() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Split Payment Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _payment!.splitPayments.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final split = _payment!.splitPayments[index];
                return Row(
                  children: [
                    Icon(
                      PaymentRecordService.getPaymentMethodIcon(split.method),
                      size: 20,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(_getPaymentMethodName(split.method)),
                    ),
                    Text(
                      PaymentRecordService.formatCurrency(split.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? statusColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: statusColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalRow(String label, double amount,
      {bool isTotal = false, bool isDiscount = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal || isBold ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.purple : null,
          ),
        ),
        Text(
          PaymentRecordService.formatCurrency(amount),
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal || isBold ? FontWeight.bold : FontWeight.normal,
            color: isTotal
                ? Colors.purple
                : isDiscount
                    ? Colors.green
                    : null,
          ),
        ),
      ],
    );
  }

  String _getBusinessUnitName(String unit) {
    switch (unit) {
      case 'gym':
        return 'The Ring - Fitness Center';
      case 'spa':
        return 'The Olive Room - Wellness Spa';
      case 'manufacturing':
        return 'The Edit Collection';
      case 'childcare':
        return "The Women's Den - Childcare";
      case 'marketing':
        return 'TWD Marketing';
      default:
        return unit;
    }
  }

  String _getPaymentTypeName(String type) {
    switch (type) {
      case 'subscription':
        return 'Subscription';
      case 'service':
        return 'Service';
      case 'product':
        return 'Product';
      case 'membership':
        return 'Membership';
      case 'class':
        return 'Class';
      default:
        return type;
    }
  }

  String _getPaymentMethodName(String method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Card Payment';
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'mobile_money':
        return 'Mobile Money';
      case 'account_balance':
        return 'Account Balance';
      case 'split':
        return 'Split Payment';
      default:
        return method;
    }
  }
}
