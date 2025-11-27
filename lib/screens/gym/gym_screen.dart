import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/gym_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/membership_provider.dart';
import '../../services/gym_service.dart';
import 'gym_booking_confirmation.dart';

class GymScreen extends StatefulWidget {
  const GymScreen({super.key});

  @override
  State<GymScreen> createState() => _GymScreenState();
}

class _GymScreenState extends State<GymScreen> with SingleTickerProviderStateMixin {
  final GymService _gymService = GymService();
  late TabController _tabController;

  List<GymClass> _classes = [];
  CircuitQueueStatus? _queueStatus;
  bool _isLoadingClasses = true;
  bool _isLoadingQueue = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild to update FAB based on tab
    });
    _loadClasses();
    _loadQueueStatus();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _isLoadingClasses = true;
      _errorMessage = null;
    });

    try {
      final classes = await _gymService.getClasses();
      setState(() {
        _classes = classes;
        _isLoadingClasses = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load classes';
        _isLoadingClasses = false;
      });
    }
  }

  Future<void> _loadQueueStatus() async {
    setState(() {
      _isLoadingQueue = true;
    });

    try {
      final status = await _gymService.getCircuitQueueStatus();
      setState(() {
        _queueStatus = status;
        _isLoadingQueue = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingQueue = false;
      });
    }
  }

  Future<void> _bookClass(GymClass gymClass) async {
    final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    String? membershipId = membershipProvider.currentMembership?.membershipId;

    if (membershipId == null && authProvider.user != null) {
      await membershipProvider.loadMembership(authProvider.user!.id);
      membershipId = membershipProvider.currentMembership?.membershipId;
    }

    if (membershipId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Active membership required to book classes'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final result = await _gymService.bookClass(
      gymClass.id,
      membershipId: membershipId,
    );

    if (mounted) {
      Navigator.pop(context); // Close loading dialog

      if (result['success']) {
        // Navigate to confirmation screen with QR code
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GymBookingConfirmationScreen(
              bookingData: result['booking'] ?? {},
              className: gymClass.name,
              classTime: gymClass.startTime,
              instructor: gymClass.instructorName,
            ),
          ),
        ).then((_) => _loadClasses());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to book class'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _joinCircuitQueue() async {
    setState(() {
      _isLoadingQueue = true;
    });

    final result = await _gymService.joinCircuitQueue();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Joined queue'),
          backgroundColor: result['success'] ? AppColors.success : AppColors.error,
        ),
      );

      if (result['success']) {
        _loadQueueStatus();
      } else {
        setState(() {
          _isLoadingQueue = false;
        });
      }
    }
  }

  Future<void> _leaveCircuitQueue() async {
    final result = await _gymService.leaveCircuitQueue();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Left queue'),
          backgroundColor: result['success'] ? AppColors.success : AppColors.error,
        ),
      );

      if (result['success']) {
        setState(() {
          _queueStatus = null;
        });
      }
    }
  }

  void _showQuickClassBooking() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Book a Class',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select a class to reserve your spot',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.grey600,
                          ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _classes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.event_busy, size: 80, color: AppColors.grey300),
                            const SizedBox(height: 16),
                            Text(
                              'No classes available',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.grey500,
                                  ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _classes.length,
                        itemBuilder: (context, index) {
                          final gymClass = _classes[index];
                          final isBookable = gymClass.isBookable;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: isBookable
                                  ? () {
                                      Navigator.pop(context);
                                      _bookClass(gymClass);
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.gym.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(Icons.fitness_center, color: AppColors.gym, size: 24),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                gymClass.name,
                                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                gymClass.instructorName,
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                      color: AppColors.grey600,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isBookable)
                                          _buildAvailabilityTag(gymClass)
                                        else
                                          const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.grey400),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 14, color: AppColors.grey500),
                                        const SizedBox(width: 4),
                                        Text(
                                          DateFormat('MMM dd, hh:mm a').format(gymClass.startTime),
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                        const SizedBox(width: 12),
                                        const Icon(Icons.timer, size: 14, color: AppColors.grey500),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${gymClass.duration} min',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                        const Spacer(),
                                        Text(
                                          gymClass.isFull
                                              ? 'Class full'
                                              : '${gymClass.spotsAvailable} spots left',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: gymClass.isFull
                                                    ? AppColors.error
                                                    : (gymClass.spotsAvailable < 5
                                                        ? AppColors.warning
                                                        : AppColors.grey700),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym & Fitness'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'pt_trainers':
                  Navigator.pushNamed(context, '/trainers');
                  break;
                case 'pt_bookings':
                  Navigator.pushNamed(context, '/pt-bookings');
                  break;
                case 'progress':
                  // Navigate to progress photos
                  break;
                case 'leaderboard':
                  // Navigate to leaderboard
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'pt_trainers',
                child: Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 12),
                    Text('Personal Trainers'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'pt_bookings',
                child: Row(
                  children: [
                    Icon(Icons.event, size: 20),
                    SizedBox(width: 12),
                    Text('My PT Sessions'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'progress',
                child: Row(
                  children: [
                    Icon(Icons.photo_camera, size: 20),
                    SizedBox(width: 12),
                    Text('Progress Photos'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'leaderboard',
                child: Row(
                  children: [
                    Icon(Icons.leaderboard, size: 20),
                    SizedBox(width: 12),
                    Text('Leaderboard'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Classes', icon: Icon(Icons.calendar_today)),
            Tab(text: 'Circuit Training', icon: Icon(Icons.fitness_center)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildClassesTab(),
          _buildCircuitTab(),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _showQuickClassBooking,
              backgroundColor: AppColors.gym,
              icon: const Icon(Icons.fitness_center),
              label: const Text('Book Class'),
            )
          : null,
    );
  }

  Widget _buildClassesTab() {
    if (_isLoadingClasses) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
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
              onPressed: _loadClasses,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_classes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_busy,
              size: 80,
              color: AppColors.grey300,
            ),
            const SizedBox(height: 16),
            Text(
              'No classes available',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadClasses,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _classes.length,
        itemBuilder: (context, index) {
          final gymClass = _classes[index];
          return _buildClassCard(gymClass);
        },
      ),
    );
  }

  Widget _buildClassCard(GymClass gymClass) {
    final isBookable = gymClass.isBookable;
    final availabilityLabel = _getAvailabilityLabel(gymClass);
    final progressValue = gymClass.capacity > 0
        ? (gymClass.enrolled / gymClass.capacity).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.gym.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.fitness_center,
                    color: AppColors.gym,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gymClass.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 14, color: AppColors.grey500),
                          const SizedBox(width: 4),
                          Text(
                            gymClass.instructorName,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getDifficultyColor(gymClass.difficulty).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        gymClass.difficulty,
                        style: TextStyle(
                          color: _getDifficultyColor(gymClass.difficulty),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (!isBookable) _buildAvailabilityTag(gymClass),
                  ],
                )
              ],
            ),
            const SizedBox(height: 12),
            Text(
              gymClass.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _buildInfoChip(
                  Icons.access_time,
                  DateFormat('MMM dd, hh:mm a').format(gymClass.startTime),
                ),
                _buildInfoChip(
                  Icons.timer,
                  '${gymClass.duration} min',
                ),
                if (gymClass.location.isNotEmpty)
                  _buildInfoChip(
                    Icons.location_on,
                    gymClass.location,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progressValue,
                    backgroundColor: AppColors.grey200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      gymClass.isFull ? AppColors.error : AppColors.gym,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  gymClass.isFull ? 'Class full' : '${gymClass.spotsAvailable} spots left',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: gymClass.isFull
                            ? AppColors.error
                            : (gymClass.spotsAvailable < 5 ? AppColors.warning : AppColors.grey700),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isBookable ? () => _bookClass(gymClass) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gym,
                ),
                child: Text(isBookable ? 'Book Class' : availabilityLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircuitTab() {
    return RefreshIndicator(
      onRefresh: _loadQueueStatus,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gym, AppColors.gym.withValues(alpha: 0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.fitness_center,
                    size: 64,
                    color: AppColors.white,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Circuit Training',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'High-intensity interval training with equipment rotation',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_isLoadingQueue)
              const Center(child: CircularProgressIndicator())
            else if (_queueStatus != null && _queueStatus!.isActive)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'You\'re in the queue!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildQueueInfo(
                            'Position',
                            '${_queueStatus!.position}',
                            Icons.people,
                          ),
                          _buildQueueInfo(
                            'Wait Time',
                            '${_queueStatus!.estimatedWaitTime} min',
                            Icons.timer,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _leaveCircuitQueue,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                          ),
                          child: const Text('Leave Queue'),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _joinCircuitQueue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gym,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Join Circuit Queue'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityTag(GymClass gymClass) {
    final color = _getAvailabilityColor(gymClass);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _getAvailabilityLabel(gymClass).toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getAvailabilityLabel(GymClass gymClass) {
    if (gymClass.status == 'cancelled') {
      return 'Cancelled';
    }
    if (gymClass.isPast) {
      return 'Class ended';
    }
    if (gymClass.isFull) {
      return 'Class full';
    }
    return 'Available';
  }

  Color _getAvailabilityColor(GymClass gymClass) {
    if (gymClass.status == 'cancelled') {
      return AppColors.error;
    }
    if (gymClass.isPast) {
      return AppColors.grey500;
    }
    if (gymClass.isFull) {
      return AppColors.error;
    }
    return AppColors.success;
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.grey600),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: AppColors.gym),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.gym,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.grey600,
              ),
        ),
      ],
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return AppColors.success;
      case 'intermediate':
        return AppColors.warning;
      case 'advanced':
        return AppColors.error;
      default:
        return AppColors.grey500;
    }
  }
}
