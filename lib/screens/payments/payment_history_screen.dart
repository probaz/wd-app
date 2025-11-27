import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/payment_record_service.dart';
import 'payment_detail_screen.dart';
import 'account_balance_screen.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final PaymentRecordService _paymentService = PaymentRecordService();

  List<PaymentRecord> _payments = [];
  PaymentSummary? _summary;
  bool _loading = true;
  String? _error;

  int _currentPage = 1;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  String? _selectedBusinessUnit;
  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadPayments();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (_hasMore && !_loading) {
        _loadMorePayments();
      }
    }
  }

  Future<void> _loadPayments() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _paymentService.getPaymentHistory(
        businessUnit: _selectedBusinessUnit,
        status: _selectedStatus,
        startDate: _startDate?.toIso8601String(),
        endDate: _endDate?.toIso8601String(),
        page: 1,
        limit: 20,
      );

      setState(() {
        _payments = response.payments;
        _summary = response.summary;
        _hasMore = response.pagination.hasMore;
        _currentPage = 1;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMorePayments() async {
    setState(() {
      _loading = true;
    });

    try {
      final response = await _paymentService.getPaymentHistory(
        businessUnit: _selectedBusinessUnit,
        status: _selectedStatus,
        startDate: _startDate?.toIso8601String(),
        endDate: _endDate?.toIso8601String(),
        page: _currentPage + 1,
        limit: 20,
      );

      setState(() {
        _payments.addAll(response.payments);
        _hasMore = response.pagination.hasMore;
        _currentPage++;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Payments'),
        content: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Business Unit Filter
              DropdownButtonFormField<String?>(
                value: _selectedBusinessUnit,
                decoration: const InputDecoration(
                  labelText: 'Business Unit',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All')),
                  const DropdownMenuItem(value: 'gym', child: Text('Gym')),
                  const DropdownMenuItem(value: 'spa', child: Text('Spa')),
                  const DropdownMenuItem(value: 'manufacturing', child: Text('Manufacturing')),
                  const DropdownMenuItem(value: 'childcare', child: Text('Childcare')),
                  const DropdownMenuItem(value: 'marketing', child: Text('Marketing')),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    _selectedBusinessUnit = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Status Filter
              DropdownButtonFormField<String?>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All')),
                  const DropdownMenuItem(value: 'completed', child: Text('Completed')),
                  const DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  const DropdownMenuItem(value: 'refunded', child: Text('Refunded')),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    _selectedStatus = value;
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedBusinessUnit = null;
                _selectedStatus = null;
                _startDate = null;
                _endDate = null;
              });
              Navigator.pop(context);
              _loadPayments();
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _loadPayments();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AccountBalanceScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPayments,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _payments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPayments,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_payments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No payment history'),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (_summary != null) _buildSummaryCard(),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _payments.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _payments.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final payment = _payments[index];
              return _buildPaymentCard(payment);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade400, Colors.purple.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                'Total Spent',
                PaymentRecordService.formatCurrency(_summary!.totalRevenue),
              ),
              _buildSummaryItem(
                'Payments',
                _summary!.totalPayments.toString(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                'Average',
                PaymentRecordService.formatCurrency(_summary!.averagePayment),
              ),
              _buildSummaryItem(
                'Refunds',
                PaymentRecordService.formatCurrency(_summary!.totalRefunds),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentCard(PaymentRecord payment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentDetailScreen(paymentId: payment.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.description,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          payment.paymentNumber,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    PaymentRecordService.formatCurrency(payment.totalAmount),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  _buildInfoChip(
                    icon: Icons.business,
                    label: _getBusinessUnitName(payment.businessUnit),
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    icon: PaymentRecordService.getPaymentMethodIcon(
                      payment.paymentMethod,
                    ),
                    label: _getPaymentMethodName(payment.paymentMethod),
                  ),
                  const Spacer(),
                  _buildStatusChip(payment.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    PaymentRecordService.formatDateTime(payment.paymentDate),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (payment.receiptGenerated)
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[700]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final color = PaymentRecordService.getPaymentStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _getBusinessUnitName(String unit) {
    switch (unit) {
      case 'gym':
        return 'Gym';
      case 'spa':
        return 'Spa';
      case 'manufacturing':
        return 'Shop';
      case 'childcare':
        return 'Childcare';
      case 'marketing':
        return 'Marketing';
      default:
        return unit;
    }
  }

  String _getPaymentMethodName(String method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Card';
      case 'bank_transfer':
        return 'Bank';
      case 'mobile_money':
        return 'Mobile';
      case 'account_balance':
        return 'Account';
      case 'split':
        return 'Split';
      default:
        return method;
    }
  }
}
