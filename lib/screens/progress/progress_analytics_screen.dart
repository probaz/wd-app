import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/progress_photo_service.dart';

class ProgressAnalyticsScreen extends StatefulWidget {
  final String? customerId;

  const ProgressAnalyticsScreen({super.key, this.customerId});

  @override
  State<ProgressAnalyticsScreen> createState() => _ProgressAnalyticsScreenState();
}

class _ProgressAnalyticsScreenState extends State<ProgressAnalyticsScreen> {
  final ProgressPhotoService _progressService = ProgressPhotoService();
  bool _isLoading = true;
  String _selectedTab = 'gym'; // gym or spa
  Map<String, dynamic>? _gymAnalytics;
  Map<String, dynamic>? _spaAnalytics;
  Map<String, dynamic>? _summary;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final customerId = widget.customerId ?? authProvider.user?.id;

      if (customerId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final results = await Future.wait([
        _progressService.getGymAnalytics(customerId),
        _progressService.getSpaAnalytics(customerId: customerId),
        _progressService.getProgressSummary(customerId),
      ]);

      setState(() {
        _gymAnalytics = results[0];
        _spaAnalytics = results[1];
        _summary = results[2];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading analytics: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            tooltip: 'View Gallery',
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/progress-gallery');
              if (result == true) {
                _loadAnalytics();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnalytics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Tab Selector
                    _buildTabSelector(),

                    // Summary Cards
                    _buildSummaryCards(),

                    // Content based on selected tab
                    if (_selectedTab == 'gym')
                      _buildGymAnalytics()
                    else
                      _buildSpaAnalytics(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final route = _selectedTab == 'gym'
              ? '/upload-gym-progress'
              : '/upload-spa-progress';
          final result = await Navigator.pushNamed(context, route);
          if (result == true) {
            _loadAnalytics();
          }
        },
        icon: const Icon(Icons.add_photo_alternate),
        label: Text(_selectedTab == 'gym' ? 'Add Gym Photo' : 'Add Spa Photo'),
      ),
    );
  }

  Widget _buildTabSelector() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton('gym', 'Gym Progress'),
          ),
          Expanded(
            child: _buildTabButton('spa', 'Spa Treatments'),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String tab, String label) {
    final isSelected = _selectedTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.grey600,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    if (_summary == null) return const SizedBox.shrink();

    final gym = _summary!['gym'] ?? {};
    final spa = _summary!['spa'] ?? {};

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              'Gym Photos',
              '${gym['totalPhotos'] ?? 0}',
              Icons.fitness_center,
              AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSummaryCard(
              'Spa Sessions',
              '${spa['totalTreatments'] ?? 0}',
              Icons.spa,
              Colors.purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGymAnalytics() {
    if (_gymAnalytics == null) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text('No gym progress data available'),
        ),
      );
    }

    final measurements = _gymAnalytics!['measurements'] as Map<String, dynamic>? ?? {};
    final overallProgress = _gymAnalytics!['overallProgress'] as Map<String, dynamic>?;
    final milestones = _gymAnalytics!['milestones'] as List? ?? [];
    final consistencyScore = _gymAnalytics!['consistencyScore'] as Map<String, dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overall Progress Card
        if (overallProgress != null) _buildOverallProgressCard(overallProgress),

        // Consistency Score
        if (consistencyScore != null) _buildConsistencyCard(consistencyScore),

        // Measurements Trends
        if (measurements.isNotEmpty) _buildMeasurementsTrends(measurements),

        // Milestones
        if (milestones.isNotEmpty) _buildMilestones(milestones),
      ],
    );
  }

  Widget _buildOverallProgressCard(Map<String, dynamic> progress) {
    final score = progress['score'] ?? 0;
    final grade = progress['grade'] ?? 'N/A';

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overall Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '$score',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const Text(
                      'Score',
                      style: TextStyle(
                        color: AppColors.grey600,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      grade,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    const Text(
                      'Grade',
                      style: TextStyle(
                        color: AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsistencyCard(Map<String, dynamic> consistency) {
    final score = consistency['score'] ?? 0;
    final avgInterval = consistency['averageInterval'] ?? 0;
    final recommendation = consistency['recommendation'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Consistency Score',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$score/100',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: score >= 80 ? Colors.green : score >= 60 ? Colors.orange : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: score / 100,
              backgroundColor: AppColors.grey200,
              color: score >= 80 ? Colors.green : score >= 60 ? Colors.orange : Colors.red,
            ),
            const SizedBox(height: 12),
            Text(
              'Average interval: $avgInterval days',
              style: const TextStyle(color: AppColors.grey600),
            ),
            const SizedBox(height: 8),
            Text(
              recommendation,
              style: const TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementsTrends(Map<String, dynamic> measurements) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Measurement Changes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...measurements.entries.map((entry) {
              final field = entry.key;
              final data = entry.value as Map<String, dynamic>;
              final change = data['change'] ?? 0.0;
              final percentChange = data['percentChange'] ?? 0.0;

              return _buildMeasurementRow(
                _formatFieldName(field),
                data['start']?.toString() ?? '0',
                data['current']?.toString() ?? '0',
                change.toString(),
                percentChange.toString(),
                data['trend'] ?? 'stable',
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementRow(
    String label,
    String start,
    String current,
    String change,
    String percentChange,
    String trend,
  ) {
    Color trendColor = AppColors.grey600;
    IconData trendIcon = Icons.trending_flat;

    if (trend == 'increasing') {
      trendColor = Colors.green;
      trendIcon = Icons.trending_up;
    } else if (trend == 'decreasing') {
      trendColor = Colors.red;
      trendIcon = Icons.trending_down;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text('$start → $current', style: const TextStyle(fontSize: 12)),
          ),
          Icon(trendIcon, size: 16, color: trendColor),
          const SizedBox(width: 4),
          Text(
            '$change ($percentChange%)',
            style: TextStyle(
              fontSize: 12,
              color: trendColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestones(List milestones) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Milestones',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...milestones.map((milestone) {
              final type = milestone['type'] ?? '';
              final date = DateTime.parse(milestone['date']);
              final description = milestone['description'] ?? '';
              final achievement = milestone['achievement'];

              IconData icon = Icons.flag;
              Color color = AppColors.primary;

              if (type == 'weight_loss') {
                icon = Icons.trending_down;
                color = Colors.green;
              } else if (type == 'muscle_gain') {
                icon = Icons.fitness_center;
                color = Colors.blue;
              } else if (type == 'body_fat_reduction') {
                icon = Icons.show_chart;
                color = Colors.orange;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            description,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            DateFormat.yMMMd().format(date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (achievement == 'major')
                      const Icon(Icons.stars, color: Colors.amber, size: 20),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSpaAnalytics() {
    if (_spaAnalytics == null) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text('No spa treatment data available'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Treatment effectiveness by type
        ..._spaAnalytics!.entries.map((entry) {
          final treatmentType = entry.key;
          final data = entry.value as Map<String, dynamic>;

          return _buildTreatmentCard(treatmentType, data);
        }).toList(),
      ],
    );
  }

  Widget _buildTreatmentCard(String treatmentType, Map<String, dynamic> data) {
    final totalSessions = data['totalSessions'] ?? 0;
    final improvements = data['improvements'] as Map<String, dynamic>? ?? {};
    final satisfaction = data['overallSatisfaction'] as Map<String, dynamic>? ?? {};

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatFieldName(treatmentType),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text('Total Sessions: $totalSessions'),
            if (satisfaction['score'] != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Satisfaction: '),
                  Text(
                    '${satisfaction['score']}/100 (${satisfaction['grade']})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
            if (improvements['topImprovements'] != null) ...[
              const SizedBox(height: 16),
              const Text(
                'Top Improvements:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...(improvements['topImprovements'] as List).map((improvement) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(improvement['improvement'] ?? ''),
                      const Spacer(),
                      Text(
                        '${improvement['percentage']}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.grey600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ],
        ),
      ),
    );
  }

  String _formatFieldName(String field) {
    return field
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
