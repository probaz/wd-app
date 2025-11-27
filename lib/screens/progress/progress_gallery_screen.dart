import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/progress_photo_service.dart';

class ProgressGalleryScreen extends StatefulWidget {
  const ProgressGalleryScreen({super.key});

  @override
  State<ProgressGalleryScreen> createState() => _ProgressGalleryScreenState();
}

class _ProgressGalleryScreenState extends State<ProgressGalleryScreen> {
  final ProgressPhotoService _progressService = ProgressPhotoService();
  bool _isLoading = true;
  String _selectedTab = 'gym'; // gym or spa
  Map<String, dynamic>? _gallery;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  Future<void> _loadGallery() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final customerId = authProvider.user?.id;

      if (customerId == null) {
        setState(() {
          _error = 'User not logged in';
          _isLoading = false;
        });
        return;
      }

      final gallery = await _progressService.getProgressGallery(
        customerId: customerId,
      );

      setState(() {
        _gallery = gallery;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress Photos'),
        elevation: 0,
        backgroundColor: AppColors.gym,
      ),
      body: Column(
        children: [
          // Tab Selector
          Container(
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 'gym'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _selectedTab == 'gym'
                                ? AppColors.gym
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        color: _selectedTab == 'gym'
                            ? AppColors.gym.withOpacity(0.1)
                            : Colors.white,
                      ),
                      child: Text(
                        'Gym Progress',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _selectedTab == 'gym'
                              ? AppColors.gym
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 'spa'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _selectedTab == 'spa'
                                ? AppColors.spa
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        color: _selectedTab == 'spa'
                            ? AppColors.spa.withOpacity(0.1)
                            : Colors.white,
                      ),
                      child: Text(
                        'Spa Progress',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _selectedTab == 'spa'
                              ? AppColors.spa
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Gallery Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                size: 64, color: Colors.red[300]),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading photos',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadGallery,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _buildGalleryContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryContent() {
    if (_gallery == null) {
      return const Center(child: Text('No data available'));
    }

    final List<dynamic> photos = _selectedTab == 'gym'
        ? (_gallery!['gym'] ?? [])
        : (_gallery!['spa'] ?? []);

    if (photos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No photos yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedTab == 'gym'
                  ? 'Start tracking your gym progress'
                  : 'Start tracking your spa treatments',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadGallery,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: photos.length,
        itemBuilder: (context, index) {
          final photo = photos[index];
          return _selectedTab == 'gym'
              ? _buildGymPhotoCard(photo)
              : _buildSpaPhotoCard(photo);
        },
      ),
    );
  }

  Widget _buildGymPhotoCard(Map<String, dynamic> photo) {
    final dateTaken = photo['dateTaken'] != null
        ? DateTime.parse(photo['dateTaken'])
        : null;
    final photoType = photo['photoType'] ?? 'progress';
    final measurements = photo['measurements'] as Map<String, dynamic>?;

    return GestureDetector(
      onTap: () => _showPhotoDetail(photo, 'gym'),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  photo['photoUrl'] ?? '',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image,
                          size: 48, color: Colors.grey),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo Type Badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gym.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      photoType.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gym,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Date
                  if (dateTaken != null)
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM dd, yyyy').format(dateTaken),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),

                  // Weight if available
                  if (measurements?['weight'] != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.monitor_weight,
                            size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${measurements!['weight']} kg',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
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

  Widget _buildSpaPhotoCard(Map<String, dynamic> photo) {
    final dateTaken = photo['dateTaken'] != null
        ? DateTime.parse(photo['dateTaken'])
        : null;
    final treatmentType = photo['treatmentType'] ?? 'treatment';
    final treatmentName = photo['treatmentName'];

    // Determine which photo to display (before or after)
    final photoUrl = photo['afterPhoto'] ?? photo['beforePhoto'];

    return GestureDetector(
      onTap: () => _showPhotoDetail(photo, 'spa'),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: photoUrl != null
                    ? Image.network(
                        photoUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image,
                                size: 48, color: Colors.grey),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes !=
                                        null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.spa,
                            size: 48, color: Colors.grey),
                      ),
              ),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Treatment Type Badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.spa.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      treatmentType.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.spa,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Treatment Name
                  if (treatmentName != null)
                    Text(
                      treatmentName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  // Date
                  if (dateTaken != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM dd, yyyy').format(dateTaken),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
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

  void _showPhotoDetail(Map<String, dynamic> photo, String type) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            // Photo
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: type == 'gym'
                    ? Image.network(
                        photo['photoUrl'] ?? '',
                        fit: BoxFit.contain,
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (photo['beforePhoto'] != null) ...[
                            const Text('Before',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16)),
                            const SizedBox(height: 8),
                            Image.network(photo['beforePhoto'],
                                fit: BoxFit.contain),
                            const SizedBox(height: 16),
                          ],
                          if (photo['afterPhoto'] != null) ...[
                            const Text('After',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16)),
                            const SizedBox(height: 8),
                            Image.network(photo['afterPhoto'],
                                fit: BoxFit.contain),
                          ],
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Details Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (type == 'gym') ..._buildGymDetails(photo),
                  if (type == 'spa') ..._buildSpaDetails(photo),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGymDetails(Map<String, dynamic> photo) {
    final measurements = photo['measurements'] as Map<String, dynamic>?;
    final notes = photo['notes'];
    final dateTaken = photo['dateTaken'] != null
        ? DateTime.parse(photo['dateTaken'])
        : null;

    return [
      Text(
        'Photo Type: ${photo['photoType'] ?? 'N/A'}',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      if (dateTaken != null) ...[
        const SizedBox(height: 8),
        Text(
          'Date: ${DateFormat('MMMM dd, yyyy').format(dateTaken)}',
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
      ],
      if (measurements != null && measurements.isNotEmpty) ...[
        const SizedBox(height: 12),
        const Text(
          'Measurements:',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (measurements['weight'] != null)
          _buildMeasurementRow('Weight', '${measurements['weight']} kg'),
        if (measurements['bodyFat'] != null)
          _buildMeasurementRow('Body Fat', '${measurements['bodyFat']}%'),
        if (measurements['chest'] != null)
          _buildMeasurementRow('Chest', '${measurements['chest']} cm'),
        if (measurements['waist'] != null)
          _buildMeasurementRow('Waist', '${measurements['waist']} cm'),
        if (measurements['hips'] != null)
          _buildMeasurementRow('Hips', '${measurements['hips']} cm'),
        if (measurements['biceps'] != null)
          _buildMeasurementRow('Biceps', '${measurements['biceps']} cm'),
        if (measurements['thighs'] != null)
          _buildMeasurementRow('Thighs', '${measurements['thighs']} cm'),
      ],
      if (notes != null && notes.isNotEmpty) ...[
        const SizedBox(height: 12),
        const Text(
          'Notes:',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          notes,
          style: TextStyle(fontSize: 13, color: Colors.grey[700]),
        ),
      ],
    ];
  }

  List<Widget> _buildSpaDetails(Map<String, dynamic> photo) {
    final dateTaken = photo['dateTaken'] != null
        ? DateTime.parse(photo['dateTaken'])
        : null;
    final observations = photo['observations'] as Map<String, dynamic>?;

    return [
      Text(
        photo['treatmentName'] ?? 'Spa Treatment',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(
        'Type: ${photo['treatmentType'] ?? 'N/A'}',
        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
      ),
      if (dateTaken != null) ...[
        const SizedBox(height: 8),
        Text(
          'Date: ${DateFormat('MMMM dd, yyyy').format(dateTaken)}',
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
      ],
      if (photo['sessionNumber'] != null) ...[
        const SizedBox(height: 8),
        Text(
          'Session ${photo['sessionNumber']}${photo['totalSessionsPlanned'] != null ? ' of ${photo['totalSessionsPlanned']}' : ''}',
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
      ],
      if (observations != null && observations.isNotEmpty) ...[
        const SizedBox(height: 12),
        const Text(
          'Observations:',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...observations.entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${e.key}: ${e.value}',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            )),
      ],
    ];
  }

  Widget _buildMeasurementRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black),
          ),
        ],
      ),
    );
  }
}
