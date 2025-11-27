import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/circuit_service.dart';
import '../../models/circuit_model.dart';

class CircuitSessionScreen extends StatefulWidget {
  const CircuitSessionScreen({super.key});

  @override
  State<CircuitSessionScreen> createState() => _CircuitSessionScreenState();
}

class _CircuitSessionScreenState extends State<CircuitSessionScreen> {
  final CircuitService _circuitService = CircuitService();

  CircuitSession? _currentSession;
  CircuitQueueStatus? _queueStatus;
  bool _isLoading = false;
  bool _isInQueue = false;
  bool _isInSession = false;

  // Session tracking
  int _currentRound = 1;
  final List<Map<String, dynamic>> _recordedRounds = [];
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _checkQueueStatus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkQueueStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return;

    setState(() => _isLoading = true);

    final status = await _circuitService.getQueueStatus(authProvider.user!.id);

    setState(() {
      _queueStatus = status;
      _isInQueue = status != null && status.position > 0;
      _isLoading = false;
    });
  }

  Future<void> _joinQueue() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return;

    setState(() => _isLoading = true);

    final result = await _circuitService.joinQueue(authProvider.user!.id);

    setState(() => _isLoading = false);

    if (result['success']) {
      setState(() {
        _currentSession = result['session'];
        _queueStatus = result['queueStatus'];
        _isInQueue = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Joined queue successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to join queue'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _startSession() async {
    if (_currentSession == null) return;

    setState(() => _isLoading = true);

    final result = await _circuitService.startSession(_currentSession!.sessionId);

    setState(() => _isLoading = false);

    if (result['success']) {
      setState(() {
        _currentSession = result['session'];
        _isInQueue = false;
        _isInSession = true;
        _elapsedSeconds = 0;
      });

      _startTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session started! Let\'s go!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _elapsedSeconds++);
    });
  }

  Future<void> _completeSession() async {
    if (_currentSession == null) return;

    _timer?.cancel();

    setState(() => _isLoading = true);

    final result = await _circuitService.completeSession(
      sessionId: _currentSession!.sessionId,
      roundsData: _recordedRounds,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      final session = result['session'] as CircuitSession?;
      final points = result['loyaltyPoints'];

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => _buildCompletionDialog(session, points),
        );
      }
    }
  }

  void _recordRound() {
    showDialog(
      context: context,
      builder: (context) => _buildRoundRecordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Circuit Training')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_isInSession) {
      return _buildSessionView();
    }

    if (_isInQueue) {
      return _buildQueueView();
    }

    return _buildJoinView();
  }

  Widget _buildJoinView() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Circuit Training'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.fitness_center,
                size: 100,
                color: AppColors.gym,
              ),
              const SizedBox(height: 24),
              const Text(
                'WITTE Circuit Training',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Join the circuit queue to start your workout',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.grey600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _joinQueue,
                  child: const Text(
                    'Join Queue',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQueueView() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Circuit Queue'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.1),
                  border: Border.all(color: AppColors.primary, width: 4),
                ),
                child: Center(
                  child: Text(
                    '#${_queueStatus?.position ?? 0}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your Position in Queue',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${_queueStatus?.totalInQueue ?? 0} people in queue',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.grey600,
                ),
              ),
              if (_queueStatus?.estimatedWaitMinutes != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Estimated wait: ${_queueStatus!.estimatedWaitMinutes} minutes',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grey600,
                  ),
                ),
              ],
              const SizedBox(height: 32),
              if (_queueStatus?.position == 1)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _startSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                    child: const Text(
                      'Start Session',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionView() {
    final duration = Duration(seconds: _elapsedSeconds);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Circuit Session'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_circle),
            onPressed: () => _showCompleteConfirmation(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Timer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.gym, AppColors.gym.withOpacity(0.7)],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'SESSION TIME',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),

          // Round Info
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CURRENT ROUND',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.grey600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#$_currentRound',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'COMPLETED',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.grey600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_recordedRounds.length} rounds',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Recorded Rounds
          Expanded(
            child: _recordedRounds.isEmpty
                ? const Center(
                    child: Text(
                      'Record your first round',
                      style: TextStyle(
                        color: AppColors.grey500,
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _recordedRounds.length,
                    itemBuilder: (context, index) {
                      final round = _recordedRounds[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          title: Text('${round['totalReps']} reps'),
                          subtitle: Text('${round['duration']} seconds'),
                        ),
                      );
                    },
                  ),
          ),

          // Record Round Button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _recordRound,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text(
                    'Record Round',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundRecordDialog() {
    final repsController = TextEditingController();
    final durationController = TextEditingController();

    return AlertDialog(
      title: Text('Record Round #$_currentRound'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: repsController,
            decoration: const InputDecoration(
              labelText: 'Total Repetitions',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: durationController,
            decoration: const InputDecoration(
              labelText: 'Duration (seconds)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final reps = int.tryParse(repsController.text) ?? 0;
            final duration = int.tryParse(durationController.text) ?? 0;

            if (reps > 0 && duration > 0) {
              setState(() {
                _recordedRounds.add({
                  'roundNumber': _currentRound,
                  'totalReps': reps,
                  'duration': duration,
                  'stations': [], // Simplified for mobile
                });
                _currentRound++;
              });
              Navigator.pop(context);
            }
          },
          child: const Text('Save Round'),
        ),
      ],
    );
  }

  void _showCompleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Session?'),
        content: Text('You have completed ${_recordedRounds.length} rounds. Are you finished?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Not Yet'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _completeSession();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionDialog(CircuitSession? session, int? points) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.celebration, color: AppColors.success, size: 32),
          SizedBox(width: 12),
          Text('Session Complete!'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (session?.summary != null) ...[
            _buildStat('Total Rounds', '${session!.summary!.totalRounds}'),
            _buildStat('Total Reps', '${session.summary!.totalRepetitions}'),
            _buildStat('Total Time', session.summary!.formattedTotalTime),
            _buildStat('Calories Burned', '${session.summary!.caloriesBurned}'),
          ],
          if (points != null) ...[
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.stars, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    '+$points Loyalty Points',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context); // Return to previous screen
          },
          child: const Text('Done'),
        ),
      ],
    );
  }

  Widget _buildStat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.grey600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
