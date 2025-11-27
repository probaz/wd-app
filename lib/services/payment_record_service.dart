import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../constants/api_constants.dart';

class PaymentRecordService {
  static final PaymentRecordService _instance = PaymentRecordService._internal();
  factory PaymentRecordService() => _instance;

  PaymentRecordService._internal();

  final ApiService _apiService = ApiService();

  /// Get customer payment history
  Future<PaymentHistoryResponse> getPaymentHistory({
    String? startDate,
    String? endDate,
    String? businessUnit,
    String? status,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final customerId = await _apiService.getCustomerId();

      if (customerId == null) {
        throw Exception('Customer ID not found');
      }

      // Build query parameters
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (startDate != null) queryParams['startDate'] = startDate;
      if (endDate != null) queryParams['endDate'] = endDate;
      if (businessUnit != null) queryParams['businessUnit'] = businessUnit;
      if (status != null) queryParams['status'] = status;

      final response = await _apiService.get(
        '/payment-records/customer/$customerId/history',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        return PaymentHistoryResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load payment history');
      }
    } catch (e) {
      debugPrint('Error getting payment history: $e');
      rethrow;
    }
  }

  /// Get payment details by ID
  Future<PaymentRecord> getPaymentDetails(String paymentId) async {
    try {
      final response = await _apiService.get(
        '/payment-records/$paymentId',
      );

      if (response.statusCode == 200) {
        final data = response.data is Map<String, dynamic>
            ? (response.data['data'] ?? response.data)
            : response.data;
        return PaymentRecord.fromJson(data);
      } else {
        throw Exception('Failed to load payment details');
      }
    } catch (e) {
      debugPrint('Error getting payment details: $e');
      rethrow;
    }
  }

  /// Get customer account balance and details
  Future<CustomerAccount> getCustomerAccount() async {
    try {
      final customerId = await _apiService.getCustomerId();

      if (customerId == null) {
        throw Exception('Customer ID not found');
      }

      final response = await _apiService.get(
        '/payment-records/customer/$customerId/account',
      );

      if (response.statusCode == 200) {
        final data = response.data is Map<String, dynamic>
            ? (response.data['data'] ?? response.data)
            : response.data;
        return CustomerAccount.fromJson(data);
      } else {
        throw Exception('Failed to load account');
      }
    } catch (e) {
      debugPrint('Error getting customer account: $e');
      rethrow;
    }
  }

  /// Get customer account statement
  Future<AccountStatement> getAccountStatement({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final customerId = await _apiService.getCustomerId();

      if (customerId == null) {
        throw Exception('Customer ID not found');
      }

      final response = await _apiService.get(
        '/payment-records/customer/$customerId/statement',
        queryParameters: {
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        final data = response.data is Map<String, dynamic>
            ? (response.data['data'] ?? response.data)
            : response.data;
        return AccountStatement.fromJson(data);
      } else {
        throw Exception('Failed to load statement');
      }
    } catch (e) {
      debugPrint('Error getting account statement: $e');
      rethrow;
    }
  }

  /// Get customer account transaction history
  Future<AccountTransactionHistory> getAccountTransactions({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final customerId = await _apiService.getCustomerId();

      if (customerId == null) {
        throw Exception('Customer ID not found');
      }

      final response = await _apiService.get(
        '/payment-records/customer/$customerId/transactions',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data is Map<String, dynamic>
            ? response.data
            : {'data': response.data};
        return AccountTransactionHistory.fromJson(data);
      } else {
        throw Exception('Failed to load transactions');
      }
    } catch (e) {
      debugPrint('Error getting account transactions: $e');
      rethrow;
    }
  }

  /// Email receipt to customer
  Future<bool> emailReceipt(String paymentId) async {
    try {
      final response = await _apiService.post(
        '/payment-records/$paymentId/receipt/email',
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error emailing receipt: $e');
      return false;
    }
  }

  /// Format currency
  static String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  /// Format date
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  /// Format datetime
  static String formatDateTime(DateTime date) {
    return '${formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Get payment status color
  static Color getPaymentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.amber;
      case 'cancelled':
        return Colors.grey;
      case 'refunded':
      case 'partially_refunded':
        return Colors.deepOrange;
      default:
        return Colors.blue;
    }
  }

  /// Get payment method icon
  static IconData getPaymentMethodIcon(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return Icons.attach_money;
      case 'card':
        return Icons.credit_card;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'mobile_money':
        return Icons.phone_android;
      case 'account_balance':
        return Icons.account_balance_wallet;
      case 'split':
        return Icons.call_split;
      default:
        return Icons.payment;
    }
  }
}

// Helpers

double _parseDouble(dynamic value, [double fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  if (value is Map) {
    final dynamic decimalValue =
        value[r'$numberDecimal'] ?? value['value'] ?? value['amount'];
    if (decimalValue != null) {
      return double.tryParse(decimalValue.toString()) ?? fallback;
    }
  }
  return double.tryParse(value.toString()) ?? fallback;
}

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is Map) {
    final dynamic intValue =
        value[r'$numberInt'] ?? value['value'] ?? value['count'];
    if (intValue != null) {
      return int.tryParse(intValue.toString()) ?? fallback;
    }
  }
  return int.tryParse(value.toString()) ?? fallback;
}

// Models

class PaymentHistoryResponse {
  final List<PaymentRecord> payments;
  final PaginationInfo pagination;
  final PaymentSummary summary;

  PaymentHistoryResponse({
    required this.payments,
    required this.pagination,
    required this.summary,
  });

  factory PaymentHistoryResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final paymentsList = data['payments'] as List? ?? [];
    final payments =
        paymentsList.map((p) => PaymentRecord.fromJson(p)).toList();

    final summaryData = data['summary'];
    PaymentSummary summary;
    if (summaryData is Map<String, dynamic> && summaryData.isNotEmpty) {
      final parsedSummary = PaymentSummary.fromJson(summaryData);
      summary = parsedSummary.hasData
          ? parsedSummary
          : PaymentSummary.fromPayments(payments);
    } else {
      summary = PaymentSummary.fromPayments(payments);
    }

    return PaymentHistoryResponse(
      payments: payments,
      pagination: PaginationInfo.fromJson(
          data['pagination'] ?? const <String, dynamic>{}),
      summary: summary,
    );
  }
}

class PaymentRecord {
  final String id;
  final String paymentNumber;
  final String? receiptNumber;
  final String businessUnit;
  final String paymentType;
  final String description;
  final List<PaymentItem> items;
  final double subtotal;
  final double tax;
  final double taxRate;
  final double discount;
  final String? discountReason;
  final double totalAmount;
  final double amountPaid;
  final double changeAmount;
  final String changeHandling;
  final String paymentMethod;
  final List<SplitPayment> splitPayments;
  final String? paymentReference;
  final String status;
  final bool receiptGenerated;
  final String? receiptUrl;
  final bool receiptEmailSent;
  final DateTime paymentDate;
  final DateTime createdAt;
  final CustomerInfo? customer;
  final EmployeeInfo? processedBy;

  PaymentRecord({
    required this.id,
    required this.paymentNumber,
    this.receiptNumber,
    required this.businessUnit,
    required this.paymentType,
    required this.description,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.taxRate,
    required this.discount,
    this.discountReason,
    required this.totalAmount,
    required this.amountPaid,
    required this.changeAmount,
    required this.changeHandling,
    required this.paymentMethod,
    required this.splitPayments,
    this.paymentReference,
    required this.status,
    required this.receiptGenerated,
    this.receiptUrl,
    required this.receiptEmailSent,
    required this.paymentDate,
    required this.createdAt,
    this.customer,
    this.processedBy,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['_id'] ?? json['id'] ?? '',
      paymentNumber: json['paymentNumber'] ?? '',
      receiptNumber: json['receiptNumber'],
      businessUnit: json['businessUnit'] ?? 'general',
      paymentType: json['paymentType'] ?? 'other',
      description: json['description'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((i) => PaymentItem.fromJson(i))
          .toList(),
      subtotal: _parseDouble(json['subtotal']),
      tax: _parseDouble(json['tax']),
      taxRate: _parseDouble(json['taxRate']),
      discount: _parseDouble(json['discount']),
      discountReason: json['discountReason'],
      totalAmount: _parseDouble(json['totalAmount']),
      amountPaid: _parseDouble(json['amountPaid']),
      changeAmount: _parseDouble(json['changeAmount']),
      changeHandling: json['changeHandling'] ?? 'returned',
      paymentMethod: json['paymentMethod'] ?? 'cash',
      splitPayments: (json['splitPayments'] as List? ?? [])
          .map((s) => SplitPayment.fromJson(s))
          .toList(),
      paymentReference: json['paymentReference'],
      status: json['status'] ?? 'completed',
      receiptGenerated: json['receiptGenerated'] ?? false,
      receiptUrl: json['receiptUrl'],
      receiptEmailSent: json['receiptEmailSent'] ?? false,
      paymentDate: DateTime.parse(json['paymentDate'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      customer: json['customer'] != null
          ? CustomerInfo.fromJson(json['customer'] is String ? {'_id': json['customer'], 'firstName': '', 'lastName': ''} : json['customer'])
          : null,
      processedBy: json['processedBy'] != null
          ? EmployeeInfo.fromJson(json['processedBy'] is String ? {'_id': json['processedBy'], 'firstName': '', 'lastName': ''} : json['processedBy'])
          : null,
    );
  }
}

class PaymentItem {
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  PaymentItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory PaymentItem.fromJson(Map<String, dynamic> json) {
    return PaymentItem(
      description: json['description'] ?? '',
      quantity: _parseInt(json['quantity'], 1),
      unitPrice: _parseDouble(json['unitPrice']),
      totalPrice: _parseDouble(json['totalPrice']),
    );
  }
}

class SplitPayment {
  final String method;
  final double amount;
  final String? reference;

  SplitPayment({
    required this.method,
    required this.amount,
    this.reference,
  });

  factory SplitPayment.fromJson(Map<String, dynamic> json) {
    return SplitPayment(
      method: json['method'] ?? 'cash',
      amount: _parseDouble(json['amount']),
      reference: json['reference'],
    );
  }
}

class CustomerInfo {
  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phone;

  CustomerInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
  });

  factory CustomerInfo.fromJson(Map<String, dynamic> json) {
    return CustomerInfo(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'],
      phone: json['phone'],
    );
  }

  String get fullName => '$firstName $lastName';
}

class EmployeeInfo {
  final String id;
  final String firstName;
  final String lastName;

  EmployeeInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  factory EmployeeInfo.fromJson(Map<String, dynamic> json) {
    return EmployeeInfo(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
    );
  }

  String get fullName => '$firstName $lastName';
}

class PaginationInfo {
  final int total;
  final int page;
  final int limit;
  final int pages;

  PaginationInfo({
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: _parseInt(json['total']),
      page: _parseInt(json['page'], 1),
      limit: _parseInt(json['limit'], 20),
      pages: _parseInt(json['pages'], 1),
    );
  }

  bool get hasMore => page < pages;
}

class PaymentSummary {
  final double totalRevenue;
  final double totalRefunds;
  final int totalPayments;
  final double averagePayment;

  PaymentSummary({
    required this.totalRevenue,
    required this.totalRefunds,
    required this.totalPayments,
    required this.averagePayment,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      totalRevenue: _parseDouble(json['totalRevenue']),
      totalRefunds: _parseDouble(json['totalRefunds']),
      totalPayments: _parseInt(json['totalPayments']),
      averagePayment: _parseDouble(json['averagePayment']),
    );
  }

  factory PaymentSummary.empty() => PaymentSummary(
        totalRevenue: 0,
        totalRefunds: 0,
        totalPayments: 0,
        averagePayment: 0,
      );

  factory PaymentSummary.fromPayments(List<PaymentRecord> payments) {
    if (payments.isEmpty) {
      return PaymentSummary.empty();
    }

    final totalRevenue = payments.fold<double>(
        0, (sum, payment) => sum + payment.totalAmount);
    final totalPayments = payments.length;
    final double averagePayment =
        totalPayments > 0 ? totalRevenue / totalPayments : 0.0;

    return PaymentSummary(
      totalRevenue: totalRevenue,
      totalRefunds: 0,
      totalPayments: totalPayments,
      averagePayment: averagePayment,
    );
  }

  bool get hasData =>
      totalRevenue > 0 ||
      totalRefunds > 0 ||
      totalPayments > 0 ||
      averagePayment > 0;
}

class CustomerAccount {
  final String id;
  final double accountBalance;
  final double totalCredits;
  final double totalDebits;
  final double totalChangeAdded;
  final double totalRefundsReceived;
  final int transactionCount;
  final String status;
  final DateTime? lastTransactionDate;

  CustomerAccount({
    required this.id,
    required this.accountBalance,
    required this.totalCredits,
    required this.totalDebits,
    required this.totalChangeAdded,
    required this.totalRefundsReceived,
    required this.transactionCount,
    required this.status,
    this.lastTransactionDate,
  });

  factory CustomerAccount.fromJson(Map<String, dynamic> json) {
    return CustomerAccount(
      id: json['_id'] ?? json['id'] ?? '',
      accountBalance: _parseDouble(json['accountBalance']),
      totalCredits: _parseDouble(json['totalCredits']),
      totalDebits: _parseDouble(json['totalDebits']),
      totalChangeAdded: _parseDouble(json['totalChangeAdded']),
      totalRefundsReceived: _parseDouble(json['totalRefundsReceived']),
      transactionCount: _parseInt(json['transactionCount']),
      status: json['status'] ?? 'active',
      lastTransactionDate: json['lastTransactionDate'] != null
          ? DateTime.parse(json['lastTransactionDate'])
          : null,
    );
  }
}

class AccountStatement {
  final StatementPeriod period;
  final double openingBalance;
  final double closingBalance;
  final double totalCredits;
  final double totalDebits;
  final List<AccountTransaction> transactions;
  final int transactionCount;

  AccountStatement({
    required this.period,
    required this.openingBalance,
    required this.closingBalance,
    required this.totalCredits,
    required this.totalDebits,
    required this.transactions,
    required this.transactionCount,
  });

  factory AccountStatement.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) {
      return AccountStatement(
        period: StatementPeriod.fromJson({}),
        openingBalance: 0,
        closingBalance: 0,
        totalCredits: 0,
        totalDebits: 0,
        transactions: const [],
        transactionCount: 0,
      );
    }

    return AccountStatement(
      period: json['period'] != null
          ? StatementPeriod.fromJson(json['period'])
          : StatementPeriod.empty(),
      openingBalance: _parseDouble(json['openingBalance']),
      closingBalance: _parseDouble(json['closingBalance']),
      totalCredits: _parseDouble(json['totalCredits']),
      totalDebits: _parseDouble(json['totalDebits']),
      transactions: (json['transactions'] as List? ?? [])
          .map((t) => AccountTransaction.fromJson(
              t is Map<String, dynamic> ? t : <String, dynamic>{}))
          .toList(),
      transactionCount: _parseInt(json['transactionCount']),
    );
  }
}

class StatementPeriod {
  final DateTime startDate;
  final DateTime endDate;

  StatementPeriod({
    required this.startDate,
    required this.endDate,
  });

  factory StatementPeriod.fromJson(Map<String, dynamic> json) {
    return StatementPeriod(
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : DateTime.now(),
    );
  }

  factory StatementPeriod.empty() =>
      StatementPeriod(startDate: DateTime.now(), endDate: DateTime.now());
}

class AccountTransaction {
  final String transactionId;
  final String type;
  final double amount;
  final double balanceAfter;
  final String description;
  final String? reference;
  final DateTime createdAt;
  final String? notes;

  AccountTransaction({
    required this.transactionId,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    required this.description,
    this.reference,
    required this.createdAt,
    this.notes,
  });

  factory AccountTransaction.fromJson(Map<String, dynamic> json) {
    return AccountTransaction(
      transactionId: json['transactionId'] ?? '',
      type: json['type'] ?? 'credit',
      amount: _parseDouble(json['amount']),
      balanceAfter: _parseDouble(json['balanceAfter']),
      description: json['description'] ?? '',
      reference: json['reference'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      notes: json['notes'],
    );
  }

  bool get isCredit => ['credit', 'refund', 'change_added', 'bonus'].contains(type);
}

class AccountTransactionHistory {
  final List<AccountTransaction> transactions;
  final int total;
  final int limit;
  final int offset;

  AccountTransactionHistory({
    required this.transactions,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory AccountTransactionHistory.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final list = data['transactions'] as List? ?? [];
    return AccountTransactionHistory(
      transactions: list
          .map((t) => AccountTransaction.fromJson(t as Map<String, dynamic>))
          .toList(),
      total: _parseInt(data['total']),
      limit: _parseInt(data['limit'], 50),
      offset: _parseInt(data['offset']),
    );
  }

  bool get hasMore => offset + transactions.length < total;
}
