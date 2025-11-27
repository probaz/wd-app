import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../models/booking_model.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
    this.onCancel,
  });

  Color _getServiceColor() {
    switch (booking.type) {
      case 'gym':
        return AppColors.gym;
      case 'spa':
        return AppColors.spa;
      case 'childcare':
        return AppColors.childcare;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildChip({
    required String label,
    required Color color,
    Color textColor = AppColors.white,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getServiceIcon() {
    switch (booking.type) {
      case 'gym':
        return Icons.fitness_center;
      case 'spa':
        return Icons.spa;
      case 'childcare':
        return Icons.child_care;
      default:
        return Icons.event;
    }
  }

  Color _getStatusColor() {
    switch (booking.status) {
      case 'confirmed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      case 'completed':
        return AppColors.grey400;
      default:
        return AppColors.grey400;
    }
  }

  @override
  Widget build(BuildContext context) {
    final serviceColor = _getServiceColor();
    final statusColor = _getStatusColor();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Service Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [serviceColor.withOpacity(0.2), serviceColor.withOpacity(0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getServiceIcon(),
                  color: serviceColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              // Booking Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: AppColors.grey500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM dd, yyyy').format(booking.dateTime),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppColors.grey500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('hh:mm a').format(booking.dateTime),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (booking.instructor != null ||
                        booking.therapist != null ||
                        booking.childName != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        booking.instructor ??
                            booking.therapist ??
                            booking.childName ??
                            '',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _buildChip(
                          label: booking.type.toUpperCase(),
                          color: serviceColor,
                        ),
                        _buildChip(
                          label: DateFormat('hh:mm a').format(booking.dateTime),
                          color: AppColors.grey200,
                          textColor: AppColors.grey700,
                          icon: Icons.access_time,
                        ),
                        if (booking.status == 'cancelled' && booking.notes != null)
                          _buildChip(
                            label: 'Cancelled',
                            color: AppColors.error.withOpacity(0.1),
                            textColor: AppColors.error,
                            icon: Icons.cancel,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        booking.status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Cancel Button
              if (booking.canCancel && onCancel != null)
                IconButton(
                  icon: const Icon(Icons.close),
                  color: AppColors.error,
                  onPressed: onCancel,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
