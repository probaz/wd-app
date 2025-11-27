import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/booking_model.dart';
import '../../services/bookings_service.dart';
import '../../widgets/booking_card.dart';
import 'booking_detail_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final BookingsService _bookingsService = BookingsService();
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Upcoming', 'Past', 'Cancelled'];

  List<Booking> _allBookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final bookings = await _bookingsService.getAllBookings();
      setState(() {
        _allBookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load bookings';
        _isLoading = false;
      });
    }
  }

  List<Booking> get _filteredBookings {
    switch (_selectedFilter) {
      case 'Upcoming':
        return _allBookings.where((b) => b.isUpcoming).toList();
      case 'Past':
        return _allBookings.where((b) => b.isPast).toList();
      case 'Cancelled':
        return _allBookings.where((b) => b.status == 'cancelled').toList();
      default:
        return _allBookings;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBookings,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final isSelected = filter == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      backgroundColor: AppColors.grey100,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.white : AppColors.grey700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Bookings List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 80,
                              color: AppColors.error.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.grey500,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadBookings,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _filteredBookings.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 80,
                                  color: AppColors.grey300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No bookings found',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        color: AppColors.grey500,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Book a service to get started',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.grey400,
                                      ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadBookings,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              itemCount: _filteredBookings.length,
                              itemBuilder: (context, index) {
                                final booking = _filteredBookings[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: BookingCard(
                                    booking: booking,
                                    onTap: () async {
                                      final refreshed = await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BookingDetailScreen(
                                            booking: booking,
                                            bookingsService: _bookingsService,
                                          ),
                                        ),
                                      );
                                      if (refreshed == true && mounted) {
                                        _loadBookings();
                                      }
                                    },
                                    onCancel: booking.canCancel
                                        ? () {
                                            _showCancelDialog(booking);
                                          }
                                        : null,
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // Show loading
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cancelling booking...'),
                  duration: Duration(seconds: 1),
                ),
              );

              // Cancel booking
              final result = await _bookingsService.cancelBooking(booking);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Booking cancelled'),
                    backgroundColor: result['success'] ? AppColors.success : AppColors.error,
                  ),
                );

                if (result['success']) {
                  _loadBookings(); // Reload bookings
                }
              }
            },
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}
