import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/progress_photo_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/progress_photo_model.dart';

class GymProgressScreen extends StatefulWidget {
  const GymProgressScreen({super.key});

  @override
  State<GymProgressScreen> createState() => _GymProgressScreenState();
}

class _GymProgressScreenState extends State<GymProgressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPhotos();
    });
  }

  Future<void> _loadPhotos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressPhotoProvider>(context, listen: false);

    if (authProvider.user != null) {
      await progressProvider.loadGymPhotos(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressProvider = Provider.of<ProgressPhotoProvider>(context);
    final photos = progressProvider.gymPhotos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym Progress'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_photo_alternate),
            onPressed: () => _showAddPhotoDialog(),
          ),
        ],
      ),
      body: progressProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : photos.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadPhotos,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: photos.length,
                    itemBuilder: (context, index) {
                      final photo = photos[index];
                      return _buildPhotoCard(photo);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.photo_camera,
              size: 80,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Progress Photos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Track your fitness journey with progress photos',
              style: TextStyle(
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddPhotoDialog(),
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Add First Photo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(GymProgressPhoto photo) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showPhotoDetail(photo),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.grey200,
                  image: DecorationImage(
                    image: NetworkImage(photo.photoUrl),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Photo Type Badge
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          photo.photoType.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMd().format(photo.date),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (photo.weight != null)
                    Row(
                      children: [
                        const Icon(Icons.monitor_weight, size: 14, color: AppColors.grey600),
                        const SizedBox(width: 4),
                        Text(
                          '${photo.weight}kg',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey600,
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

  void _showPhotoDetail(GymProgressPhoto photo) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Photo
            Container(
              constraints: const BoxConstraints(maxHeight: 400),
              child: Image.network(
                photo.photoUrl,
                fit: BoxFit.contain,
              ),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMd().format(photo.date),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (photo.weight != null) _buildMeasurement('Weight', '${photo.weight} kg'),
                  if (photo.bodyFat != null) _buildMeasurement('Body Fat', '${photo.bodyFat}%'),
                  if (photo.chest != null) _buildMeasurement('Chest', '${photo.chest} cm'),
                  if (photo.waist != null) _buildMeasurement('Waist', '${photo.waist} cm'),
                  if (photo.hips != null) _buildMeasurement('Hips', '${photo.hips} cm'),
                  if (photo.biceps != null) _buildMeasurement('Biceps', '${photo.biceps} cm'),
                  if (photo.thighs != null) _buildMeasurement('Thighs', '${photo.thighs} cm'),
                  if (photo.notes != null) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Notes:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(photo.notes!),
                  ],
                ],
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurement(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.grey600,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddPhotoDialog() async {
    final result = await Navigator.pushNamed(context, '/upload-gym-progress');

    // Reload photos if upload was successful
    if (result == true) {
      _loadPhotos();
    }
  }
}
