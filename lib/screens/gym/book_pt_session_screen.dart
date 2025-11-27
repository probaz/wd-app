import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/pt_booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/pt_booking_model.dart';

class BookPTSessionScreen extends StatefulWidget {
  final Trainer trainer;

  const BookPTSessionScreen({
    super.key,
    required this.trainer,
  });

  @override
  State<BookPTSessionScreen> createState() => _BookPTSessionScreenState();
}

class _BookPTSessionScreenState extends State<BookPTSessionScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeSlot? _selectedTimeSlot;
  String _sessionType = 'strength';
  int _duration = 60;
  final TextEditingController _goalsController = TextEditingController();

  final List<String> _sessionTypes = [
    'strength',
    'cardio',
    'hiit',
    'flexibility',
    'nutrition',
    'general',
  ];

  final Map<String, String> _sessionTypeLabels = {
    'strength': 'Strength Training',
    'cardio': 'Cardio',
    'hiit': 'HIIT',
    'flexibility': 'Flexibility',
    'nutrition': 'Nutrition Consultation',
    'general': 'General Fitness',
  };

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  @override
  void dispose() {
    _goalsController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailability() async {
    final provider = Provider.of<PTBookingProvider>(context, listen: false);
    await provider.loadTrainerAvailability(
      trainerId: widget.trainer.trainerId,
      date: _selectedDate,
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null;
      });
      _loadAvailability();
    }
  }

  Future<void> _bookSession() async {
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time slot')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ptProvider = Provider.of<PTBookingProvider>(context, listen: false);

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to book a session')),
      );
      return;
    }

    final result = await ptProvider.bookSession(
      customerId: authProvider.user!.id,
      trainerId: widget.trainer.trainerId,
      sessionDate: _selectedDate,
      startTime: _selectedTimeSlot!.startTime,
      duration: _duration,
      sessionType: _sessionType,
      goals: _goalsController.text.isNotEmpty ? _goalsController.text : null,
    );

    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Session booked successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to book session'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PTBookingProvider>(context);
    final availability = provider.selectedTrainerAvailability;

    return Scaffold(
      appBar: AppBar(
        title: Text('Book with ${widget.trainer.name}'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trainer Info Card
                  _buildTrainerInfoCard(),
                  const SizedBox(height: 24),

                  // Session Type
                  const Text(
                    'Session Type',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _sessionTypes.map((type) {
                      final isSelected = _sessionType == type;
                      return FilterChip(
                        label: Text(_sessionTypeLabels[type] ?? type),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _sessionType = type;
                          });
                        },
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        checkmarkColor: AppColors.primary,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Duration
                  const Text(
                    'Duration',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDurationChip(30),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDurationChip(60),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDurationChip(90),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Date Selection
                  const Text(
                    'Select Date',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text(DateFormat.yMMMd().format(_selectedDate)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _selectDate,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Time Slots
                  const Text(
                    'Available Time Slots',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (availability == null || availability.availableSlots.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'No available slots for this date',
                            style: TextStyle(
                              color: AppColors.grey600,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availability.availableSlots
                          .where((slot) => slot.isAvailable)
                          .map((slot) {
                        final isSelected = _selectedTimeSlot == slot;
                        return ChoiceChip(
                          label: Text(slot.displayTime),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedTimeSlot = selected ? slot : null;
                            });
                          },
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.grey700,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),

                  // Goals
                  const Text(
                    'Session Goals (Optional)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _goalsController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'What do you want to achieve in this session?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Book Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedTimeSlot != null ? _bookSession : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Book Session',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTrainerInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: widget.trainer.photoUrl != null
                  ? NetworkImage(widget.trainer.photoUrl!)
                  : null,
              child: widget.trainer.photoUrl == null
                  ? Text(
                      widget.trainer.name.isNotEmpty
                          ? widget.trainer.name[0].toUpperCase()
                          : 'T',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.trainer.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppColors.gold, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        widget.trainer.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationChip(int minutes) {
    final isSelected = _duration == minutes;
    return ChoiceChip(
      label: Center(child: Text('$minutes min')),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _duration = minutes;
          _selectedTimeSlot = null;
        });
        _loadAvailability();
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.grey700,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
