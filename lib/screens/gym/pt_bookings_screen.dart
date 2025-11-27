import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/pt_booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/pt_booking_model.dart';
import 'trainers_screen.dart';

class PTBookingsScreen extends StatefulWidget {
  const PTBookingsScreen({super.key});

  @override
  State<PTBookingsScreen> createState() => _PTBookingsScreenState();
}

class _PTBookingsScreenState extends State<PTBookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ptProvider = Provider.of<PTBookingProvider>(context, listen: false);

    if (authProvider.user != null) {
      await ptProvider.loadCustomerBookings(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PTBookingProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PT Sessions'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
          ],
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildUpcomingTab(provider),
                _buildPastTab(provider),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TrainersScreen(),
            ),
          ).then((_) => _loadBookings());
        },
        icon: const Icon(Icons.add),
        label: const Text('Book Session'),
      ),
    );
  }

  Widget _buildUpcomingTab(PTBookingProvider provider) {
    if (provider.upcomingBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.event_available,
        title: 'No Upcoming Sessions',
        message: 'Book a personal training session to get started!',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.upcomingBookings.length,
        itemBuilder: (context, index) {
          final booking = provider.upcomingBookings[index];
          return _buildBookingCard(booking, isUpcoming: true);
        },
      ),
    );
  }

  Widget _buildPastTab(PTBookingProvider provider) {
    if (provider.pastBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'No Past Sessions',
        message: 'Your completed sessions will appear here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.pastBookings.length,
        itemBuilder: (context, index) {
          final booking = provider.pastBookings[index];
          return _buildBookingCard(booking, isUpcoming: false);
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(PTBooking booking, {required bool isUpcoming}) {
    Color statusColor = AppColors.grey600;
    if (booking.status == 'completed') {
      statusColor = Colors.green;
    } else if (booking.status == 'cancelled') {
      statusColor = Colors.red;
    } else if (booking.status == 'checked_in' || booking.status == 'in_progress') {
      statusColor = AppColors.primary;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // Header with date and status
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat.yMMMd().format(booking.sessionDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.startTime} - ${booking.endTime}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    booking.statusDisplay,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body with trainer info and session details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Trainer
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: booking.trainer.photoUrl != null
                          ? NetworkImage(booking.trainer.photoUrl!)
                          : null,
                      child: booking.trainer.photoUrl == null
                          ? Text(
                              booking.trainer.name.isNotEmpty
                                  ? booking.trainer.name[0].toUpperCase()
                                  : 'T',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.trainer.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppColors.gold, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                booking.trainer.rating.toStringAsFixed(1),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Session Details
                _buildDetailRow(Icons.fitness_center, 'Type', _getSessionTypeLabel(booking.sessionType)),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.timer, 'Duration', '${booking.duration} minutes'),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.attach_money, 'Price', '\$${booking.price.toStringAsFixed(2)}'),

                // Goals
                if (booking.goals != null) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text(
                    'Goals:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.grey600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.goals!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],

                // Performance Metrics (for completed sessions)
                if (booking.performanceMetrics != null) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text(
                    'Performance:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.grey600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (booking.performanceMetrics!.exercisesCompleted != null)
                    _buildDetailRow(Icons.check_circle, 'Exercises',
                        '${booking.performanceMetrics!.exercisesCompleted}'),
                  if (booking.performanceMetrics!.caloriesBurned != null) ...[
                    const SizedBox(height: 4),
                    _buildDetailRow(Icons.local_fire_department, 'Calories',
                        '${booking.performanceMetrics!.caloriesBurned} kcal'),
                  ],
                ],

                // Loyalty Points
                if (booking.loyaltyPointsAwarded != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars, color: AppColors.gold, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '+${booking.loyaltyPointsAwarded} loyalty points earned',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Actions for upcoming bookings
                if (isUpcoming && booking.status != 'cancelled') ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Check In Button
                      if (booking.canCheckIn)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _checkIn(booking),
                            icon: const Icon(Icons.login, size: 18),
                            label: const Text('Check In'),
                          ),
                        ),

                      // Cancel Button
                      if (booking.canCancel) ...[
                        if (booking.canCheckIn) const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _cancelBooking(booking),
                            icon: const Icon(Icons.cancel, size: 18),
                            label: const Text('Cancel'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.grey600),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.grey600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _getSessionTypeLabel(String type) {
    const labels = {
      'strength': 'Strength Training',
      'cardio': 'Cardio',
      'hiit': 'HIIT',
      'flexibility': 'Flexibility',
      'nutrition': 'Nutrition',
      'general': 'General Fitness',
    };
    return labels[type] ?? type;
  }

  Future<void> _checkIn(PTBooking booking) async {
    final provider = Provider.of<PTBookingProvider>(context, listen: false);

    final result = await provider.checkIn(booking.bookingId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Checked in successfully'),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _cancelBooking(PTBooking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Session'),
        content: const Text(
          'Are you sure you want to cancel this session? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final provider = Provider.of<PTBookingProvider>(context, listen: false);
    final result = await provider.cancelBooking(bookingId: booking.bookingId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Booking cancelled'),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
      ),
    );
  }
}
