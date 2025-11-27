import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/app_theme.dart';
import '../../models/voucher_model.dart';
import '../../providers/voucher_provider.dart';

class VoucherDetailScreen extends StatelessWidget {
  final Voucher voucher;

  const VoucherDetailScreen({super.key, required this.voucher});

  @override
  Widget build(BuildContext context) {
    final Color typeColor = voucher.type == 'spa' ? AppColors.spa : AppColors.childcare;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voucher Details'),
        actions: [
          if (voucher.isTransferable && voucher.isAvailable)
            IconButton(
              icon: const Icon(Icons.send),
              tooltip: 'Transfer Voucher',
              onPressed: () => _showTransferDialog(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [typeColor, typeColor.withOpacity(0.7)],
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    voucher.type == 'spa' ? Icons.spa : Icons.child_care,
                    size: 64,
                    color: AppColors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    voucher.displayName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    voucher.sourceDisplay,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),

            // QR Code (if available)
            if (voucher.isAvailable) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Scan to Redeem',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    QrImageView(
                      data: voucher.voucherId,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: AppColors.white,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      voucher.voucherId.substring(0, 8).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.grey600,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Details
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                    icon: Icons.info_outline,
                    label: 'Status',
                    value: voucher.status.toUpperCase(),
                    valueColor: voucher.isAvailable
                        ? AppColors.success
                        : voucher.isRedeemed
                            ? AppColors.primary
                            : AppColors.grey500,
                  ),
                  const Divider(height: 32),
                  _buildDetailRow(
                    icon: Icons.calendar_today,
                    label: 'Created',
                    value: DateFormat.yMMMd().add_jm().format(voucher.createdAt),
                  ),
                  const Divider(height: 32),
                  _buildDetailRow(
                    icon: Icons.event,
                    label: 'Expires',
                    value: DateFormat.yMMMd().add_jm().format(voucher.expiresAt),
                    valueColor: voucher.isExpiringSoon ? AppColors.error : null,
                  ),
                  if (voucher.isExpiringSoon && voucher.isAvailable) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber, color: AppColors.error, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This voucher expires in ${voucher.daysUntilExpiry} days!',
                              style: const TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (voucher.redeemedAt != null) ...[
                    const Divider(height: 32),
                    _buildDetailRow(
                      icon: Icons.check_circle,
                      label: 'Redeemed At',
                      value: DateFormat.yMMMd().add_jm().format(voucher.redeemedAt!),
                    ),
                  ],
                  if (voucher.redeemedAtLocation != null) ...[
                    const Divider(height: 32),
                    _buildDetailRow(
                      icon: Icons.location_on,
                      label: 'Location',
                      value: voucher.redeemedAtLocation!.toUpperCase(),
                    ),
                  ],
                  if (voucher.value != null) ...[
                    const Divider(height: 32),
                    _buildDetailRow(
                      icon: Icons.attach_money,
                      label: 'Value',
                      value: '\$${voucher.value!.toStringAsFixed(2)}',
                      valueColor: AppColors.success,
                    ),
                  ],
                  if (voucher.notes != null && voucher.notes!.isNotEmpty) ...[
                    const Divider(height: 32),
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      voucher.notes!,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.grey600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.grey900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showTransferDialog(BuildContext context) {
    final emailController = TextEditingController();
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Transfer Voucher'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Recipient Email',
                hintText: 'Enter email address',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(
                labelText: 'Message (Optional)',
                hintText: 'Add a personal message',
                prefixIcon: Icon(Icons.message),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter recipient email'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }

              Navigator.pop(context);

              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              final voucherProvider = Provider.of<VoucherProvider>(context, listen: false);
              final result = await voucherProvider.transferVoucher(
                voucherCode: voucher.voucherId,
                recipientEmail: emailController.text.trim(),
                message: messageController.text.trim().isNotEmpty
                    ? messageController.text.trim()
                    : null,
              );

              if (context.mounted) {
                Navigator.pop(context); // Close loading

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message']),
                    backgroundColor: result['success'] ? AppColors.success : AppColors.error,
                  ),
                );

                if (result['success']) {
                  Navigator.pop(context); // Close detail screen
                }
              }
            },
            child: const Text('Transfer'),
          ),
        ],
      ),
    );
  }
}
