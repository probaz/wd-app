import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/pt_booking_provider.dart';
import '../../models/pt_booking_model.dart';
import 'book_pt_session_screen.dart';

class TrainersScreen extends StatefulWidget {
  const TrainersScreen({super.key});

  @override
  State<TrainersScreen> createState() => _TrainersScreenState();
}

class _TrainersScreenState extends State<TrainersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTrainers();
    });
  }

  Future<void> _loadTrainers() async {
    final provider = Provider.of<PTBookingProvider>(context, listen: false);
    await provider.loadTrainers();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PTBookingProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Trainers'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.trainers.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadTrainers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.trainers.length,
                    itemBuilder: (context, index) {
                      final trainer = provider.trainers[index];
                      return _buildTrainerCard(trainer);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_search,
              size: 80,
              color: AppColors.grey400,
            ),
            SizedBox(height: 16),
            Text(
              'No Trainers Available',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'There are currently no trainers available. Please check back later.',
              style: TextStyle(
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainerCard(Trainer trainer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookPTSessionScreen(trainer: trainer),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Profile Photo
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: trainer.photoUrl != null
                        ? NetworkImage(trainer.photoUrl!)
                        : null,
                    child: trainer.photoUrl == null
                        ? Text(
                            trainer.name.isNotEmpty ? trainer.name[0].toUpperCase() : 'T',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),

                  // Name and Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trainer.name,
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
                              trainer.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (trainer.totalSessions != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${trainer.totalSessions} sessions',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Book Button
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookPTSessionScreen(trainer: trainer),
                        ),
                      );
                    },
                    child: const Text('Book'),
                  ),
                ],
              ),

              // Bio
              if (trainer.bio != null) ...[
                const SizedBox(height: 12),
                Text(
                  trainer.bio!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grey700,
                  ),
                ),
              ],

              // Specialties
              if (trainer.specialties.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: trainer.specialties.map((specialty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        specialty,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              // Certifications
              if (trainer.certifications != null && trainer.certifications!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.verified, size: 16, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        trainer.certifications!.join(', '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
