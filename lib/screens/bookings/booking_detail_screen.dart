import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/app_theme.dart';
import '../../models/booking_model.dart';
import '../../services/bookings_service.dart';
import '../../services/paynow_service.dart';

class BookingDetailScreen extends StatefulWidget {
  final Booking booking;
  final BookingsService bookingsService;

  const BookingDetailScreen({
    super.key,
    required this.booking,
    required this.bookingsService,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Booking _booking;
  bool _isCancelling = false;
  bool _hasUpdates = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  Future<void> _cancelBooking() async {
    setState(() {
      _isCancelling = true;
    });

    final result = await widget.bookingsService.cancelBooking(_booking);

    if (mounted) {
      setState(() {
        _isCancelling = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to cancel booking'),
          backgroundColor:
              result['success'] ? AppColors.success : AppColors.error,
        ),
      );

      if (result['success']) {
        setState(() {
          _booking = _booking.copyWith(status: 'cancelled');
          _hasUpdates = true;
        });
      }
    }
  }

  List<Color> _getGradientColors() {
    switch (_booking.type.toLowerCase()) {
      case 'gym':
        return [const Color(0xFF8B5CF6), const Color(0xFF9D71F6)];
      case 'spa':
        return [const Color(0xFFEC4899), const Color(0xFFF472B6)];
      case 'childcare':
        return [const Color(0xFF14B8A6), const Color(0xFF2DD4BF)];
      default:
        return [AppColors.primary, AppColors.primaryLight];
    }
  }

  Color _getTypeColor() {
    switch (_booking.type.toLowerCase()) {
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

  IconData _getTypeIcon() {
    switch (_booking.type.toLowerCase()) {
      case 'gym':
        return Icons.fitness_center;
      case 'spa':
        return Icons.spa;
      case 'childcare':
        return Icons.child_care;
      default:
        return Icons.bookmark;
    }
  }

  @override
  Widget build(BuildContext context) {
    final metadata = _booking.metadata ?? {};
    final professionalName = _booking.instructor ??
        _booking.therapist ??
        metadata['therapistName'] ??
        metadata['trainerName'] ??
        metadata['therapist']?['name'] ??
        metadata['services']?[0]?['therapist']?['name'];
    final professionalRole = metadata['therapist']?['position'] ??
        metadata['therapistPosition'] ??
        metadata['trainerPosition'];

    final gradientColors = _getGradientColors();

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _hasUpdates);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.grey50,
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () => Navigator.pop(context, _hasUpdates),
          ),
          title: Text(
            _booking.title,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Header Section
              _buildHeroHeader(gradientColors),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // QR Code Section - Prominently displayed
                    _buildStunningQrSection(metadata),
                    const SizedBox(height: 20),

                    // Booking Overview
                    _buildSimpleSection(
                      title: 'Booking Overview',
                      icon: Icons.calendar_today,
                      children: [
                        _buildInfoRow(
                          'Service',
                          _booking.type.toUpperCase(),
                        ),
                        _buildInfoRow(
                          'Date',
                          DateFormat('EEEE, MMM dd, yyyy').format(_booking.dateTime),
                        ),
                        _buildInfoRow(
                          'Time',
                          DateFormat('hh:mm a').format(_booking.dateTime),
                        ),
                        const SizedBox(height: 8),
                        _buildStatusBadge(),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Professional Details
                    if (professionalName != null && professionalName.isNotEmpty)
                      _buildSimpleSection(
                        title: 'Assigned Professional',
                        icon: Icons.person,
                        children: [
                          _buildInfoRow('Name', professionalName),
                          if (professionalRole != null)
                            _buildInfoRow('Specialization', professionalRole),
                        ],
                      ),

                    if (professionalName != null && professionalName.isNotEmpty)
                      const SizedBox(height: 16),

                    // Child Details
                    if (_booking.childName != null)
                      _buildSimpleSection(
                        title: 'Child Details',
                        icon: Icons.child_care,
                        children: [
                          _buildInfoRow('Child', _booking.childName!),
                          if (metadata['child']?['age'] != null)
                            _buildInfoRow(
                              'Age',
                              '${metadata['child']['age']} years old',
                            ),
                        ],
                      ),

                    if (_booking.childName != null)
                      const SizedBox(height: 16),

                    // Additional Details
                    if (metadata.isNotEmpty && _buildMetadataRows(metadata).isNotEmpty)
                      _buildSimpleSection(
                        title: 'Booking Details',
                        icon: Icons.info_outline,
                        children: _buildMetadataRows(metadata),
                      ),

                    if (metadata.isNotEmpty && _buildMetadataRows(metadata).isNotEmpty)
                      const SizedBox(height: 16),

                    // Notes Section
                    if (_booking.notes != null && _booking.notes!.isNotEmpty)
                      _buildSimpleSection(
                        title: 'Notes',
                        icon: Icons.note_alt,
                        children: [
                          Text(
                            _booking.notes!,
                            style: const TextStyle(
                              color: AppColors.grey700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                    if (_booking.notes != null && _booking.notes!.isNotEmpty)
                      const SizedBox(height: 20),

                    // Action Buttons
                    if (_booking.canCancel)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isCancelling ? null : _cancelBooking,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isCancelling
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(AppColors.white),
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cancel, size: 20),
                                    SizedBox(width: 8),
                                    Text('Cancel Booking'),
                                  ],
                                ),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.support_agent, size: 20),
                              SizedBox(width: 8),
                              Text('Contact Support'),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader(List<Color> gradientColors) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Type Icon
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getTypeIcon(),
              size: 48,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 12),
          // Type Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
            ),
            child: Text(
              _booking.type.toUpperCase(),
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStunningQrSection(Map<String, dynamic> metadata) {
    final bookingId = metadata['bookingId'] ?? _booking.id;
    final qrData = bookingId?.toString() ?? _booking.id;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey200, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey900.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getTypeColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.qr_code_2,
                  color: _getTypeColor(),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'QR Code for Check-In',
                style: TextStyle(
                  color: AppColors.grey900,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // QR Code
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.grey50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grey300, width: 2),
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: AppColors.grey50,
            ),
          ),

          const SizedBox(height: 16),

          // Booking ID
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.confirmation_number,
                  size: 16,
                  color: AppColors.grey600,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ID: $qrData',
                    style: const TextStyle(
                      color: AppColors.grey700,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.grey50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grey200, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: _getTypeColor(),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'How to use:',
                      style: TextStyle(
                        color: AppColors.grey900,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInstructionStep('1', 'Go to the check-in kiosk'),
                _buildInstructionStep('2', 'Select "Check In"'),
                _buildInstructionStep('3', 'Choose "Scan QR Code"'),
                _buildInstructionStep('4', 'Hold this QR code to the camera'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _getTypeColor().withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: _getTypeColor(),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.grey700,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey200, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey900.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getTypeColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: _getTypeColor(), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.grey900,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (_booking.status.toLowerCase()) {
      case 'confirmed':
      case 'scheduled':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        icon = Icons.check_circle;
        break;
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        icon = Icons.schedule;
        break;
      case 'cancelled':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        icon = Icons.cancel;
        break;
      case 'completed':
        backgroundColor = const Color(0xFFE5E7EB);
        textColor = const Color(0xFF374151);
        icon = Icons.check_circle_outline;
        break;
      default:
        backgroundColor = const Color(0xFFE5E7EB);
        textColor = const Color(0xFF6B7280);
        icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 18),
          const SizedBox(width: 8),
          Text(
            _booking.status.toUpperCase(),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMetadataRows(Map<String, dynamic> metadata) {
    final rows = <Widget>[];

    void addRow(String key, dynamic value) {
      if (value == null) return;
      String display;
      if (value is num) {
        display = key.toLowerCase().contains('price')
            ? PaynowService().formatCurrency(value.toDouble(), 'USD')
            : value.toString();
      } else if (value is DateTime) {
        display = DateFormat('MMM dd, yyyy hh:mm a').format(value);
      } else if (value is String) {
        display = value;
      } else {
        display = value.toString();
      }
      rows.add(_buildInfoRow(key, display));
    }

    if (metadata.containsKey('totalAmount')) {
      addRow('Total Amount', metadata['totalAmount']);
    }
    if (metadata.containsKey('finalPrice')) {
      addRow('Final Price', metadata['finalPrice']);
    }
    if (metadata.containsKey('voucherDiscount')) {
      addRow('Voucher Discount', metadata['voucherDiscount']);
    }
    if (metadata.containsKey('location')) {
      addRow('Location', metadata['location']);
    }
    if (metadata.containsKey('duration')) {
      addRow('Duration', '${metadata['duration']} min');
    }

    return rows;
  }
}
